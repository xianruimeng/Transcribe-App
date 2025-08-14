import SwiftUI
import AVFoundation
import Foundation
import WhisperKit
import AppKit

// MARK: - Notification Names
extension Notification.Name {
    static let toggleRecording = Notification.Name("toggleRecording")
    static let showSettings = Notification.Name("showSettings")
}

// Modern real-time transcription app with SwiftUI
@main
struct TranscribeApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var appState = AppState()
    
    init() {
        print("🎤 Modern Transcribe App starting...")
        print("🖥️  Initializing with CoreML WhisperKit...")
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .frame(minWidth: 850, minHeight: 750)
                .background(Material.ultraThinMaterial)
        }
        .windowStyle(.hiddenTitleBar)
        .windowToolbarStyle(.unified)
        .windowResizability(.contentSize)
        .commands {
            CommandGroup(replacing: .newItem) { }
            CommandMenu("Recording") {
                Button("Start/Stop Recording") {
                    NotificationCenter.default.post(name: .toggleRecording, object: nil)
                }
                .keyboardShortcut("r", modifiers: [.command])
                
                Divider()
                
                Button("Show Settings") {
                    NotificationCenter.default.post(name: .showSettings, object: nil)
                }
                .keyboardShortcut(",", modifiers: [.command])
            }
        }
    }
}

// MARK: - App Delegate for Lifecycle Management
class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        print("🔄 App window closed - terminating process...")
        return true
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        print("🛑 App terminating - cleaning up resources...")
        // Cleanup will be handled by AudioManager deinit
    }
}

// MARK: - App State Management
class AppState: ObservableObject {
    @Published var isWindowFocused = true
    @Published var showingSettings = false
    @Published var currentTheme: AppTheme = .system
    
    enum AppTheme: String, CaseIterable {
        case light = "Light"
        case dark = "Dark" 
        case system = "System"
        
        var colorScheme: ColorScheme? {
            switch self {
            case .light: return .light
            case .dark: return .dark
            case .system: return nil
            }
        }
    }
}

// MARK: - Audio Manager for Real-time Recording
class AudioManager: NSObject, ObservableObject {
    @Published var isRecording = false
    @Published var transcriptionText = ""
    @Published var statusMessage = "Ready to record"
    @Published var isProcessing = false
    @Published var selectedMethod = TranscriptionMethod.openAI
    @Published var openAIAPIKey = ""
    @Published var realtimeText = ""  // For streaming display
    @Published var recordingShortcut = "Space"  // Default shortcut
    
    private var audioEngine = AVAudioEngine()
    private var audioFile: AVAudioFile?
    private var recordingURL: URL?
    private let userDefaults = UserDefaults.standard
    private var recordingTimer: Timer?
    private var chunkCounter = 0
    private var keyMonitor: Any?
    private var whisperKit: WhisperKit?
    private var audioLevelTimer: Timer?
    @Published var audioLevel: Float = 0.0
    
    enum TranscriptionMethod: String, CaseIterable {
        case openAI = "OpenAI API"
        case coreML = "Local CoreML Whisper"
        
        var description: String {
            switch self {
            case .openAI:
                return "Cloud-based transcription"
            case .coreML:
                return "Native Apple CoreML optimized"
            }
        }
        
        var icon: String {
            switch self {
            case .openAI:
                return "cloud.fill"
            case .coreML:
                return "brain.head.profile"
            }
        }
    }
    
    override init() {
        super.init()
        loadSettings()
        setupAudio()
        setupKeyboardShortcuts()
        setupWhisperKit()
        print("✅ AudioManager initialized with CoreML capabilities")
    }
    
    deinit {
        removeKeyboardShortcuts()
    }
    
    private func loadSettings() {
        if let methodString = userDefaults.string(forKey: "transcriptionMethod"),
           let method = TranscriptionMethod(rawValue: methodString) {
            selectedMethod = method
        }
        openAIAPIKey = userDefaults.string(forKey: "openAIAPIKey") ?? ""
        recordingShortcut = userDefaults.string(forKey: "recordingShortcut") ?? "Space"
    }
    
    func saveSettings() {
        userDefaults.set(selectedMethod.rawValue, forKey: "transcriptionMethod")
        userDefaults.set(openAIAPIKey, forKey: "openAIAPIKey")
        userDefaults.set(recordingShortcut, forKey: "recordingShortcut")
        
        // Update keyboard shortcuts when settings change
        setupKeyboardShortcuts()
    }
    
    // Test function for quick transcription testing
    func testTranscription() {
        print("🧪 Testing transcription functionality...")
        
        DispatchQueue.main.async {
            self.statusMessage = "🧪 Testing transcription..."
        }
        
        Task {
            do {
                // Create a test file path
                let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                let testAudioURL = documentsPath.appendingPathComponent("test_audio.wav")
                
                if FileManager.default.fileExists(atPath: testAudioURL.path) {
                    print("📁 Found test audio file, attempting transcription...")
                    
                    let result = try await transcribeAudio(url: testAudioURL)
                    
                    DispatchQueue.main.async {
                        self.transcriptionText = "🧪 Test Result: \(result)"
                        self.statusMessage = "✅ Test completed"
                        print("✅ Test transcription result: \(result)")
                    }
                } else {
                    DispatchQueue.main.async {
                        self.transcriptionText = "❌ No test audio file found at \(testAudioURL.path)"
                        self.statusMessage = "❌ Test failed - no audio file"
                        print("❌ No test audio file found")
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.transcriptionText = "❌ Test failed: \(error.localizedDescription)"
                    self.statusMessage = "❌ Test error"
                    print("❌ Test transcription failed: \(error)")
                }
            }
        }
    }
    
    private func setupAudio() {
        print("🎤 Setting up audio system...")
        
        // Request microphone permission explicitly
        AVAudioApplication.requestRecordPermission { [weak self] granted in
            DispatchQueue.main.async {
                if granted {
                    print("✅ Microphone permission granted")
                    self?.statusMessage = "Ready to record"
                } else {
                    print("❌ Microphone permission denied")
                    self?.statusMessage = "❌ Microphone access required"
                }
            }
        }
    }
    
    private func setupWhisperKit() {
        print("🔧 Starting WhisperKit setup...")
        
        DispatchQueue.main.async {
            self.statusMessage = "📥 Setting up Whisper model..."
        }
        
        // Use a more conservative approach - don't initialize until actually needed
        // This prevents app startup delays
        Task {
            await initializeWhisperKit()
        }
    }
    
    @MainActor
    private func initializeWhisperKit() async {
        print("🚀 Attempting to initialize WhisperKit...")
        
        do {
            statusMessage = "📥 Loading Whisper model (may take a moment)..."
            
            // Try the simplest possible initialization first
            whisperKit = try await WhisperKit(
                verbose: false  // Reduce logging to avoid spam
            )
            
            statusMessage = "✅ Whisper model ready"
            print("✅ WhisperKit initialized successfully")
            
        } catch {
            print("❌ WhisperKit initialization failed: \(error)")
            
            // Show error but continue - user can still use OpenAI API
            statusMessage = "⚠️ Local Whisper unavailable - OpenAI API still works"
            print("ℹ️ Note: Local transcription disabled, but OpenAI API transcription is still available")
        }
    }
    
    // Lazy initialization for WhisperKit - only initialize when actually needed for transcription
    private func ensureWhisperKitReady() async throws {
        if whisperKit == nil {
            print("🔄 WhisperKit not ready, initializing now...")
            
            DispatchQueue.main.async {
                self.statusMessage = "📥 Preparing local transcription..."
            }
            
            whisperKit = try await WhisperKit(verbose: false)
            
            DispatchQueue.main.async {
                self.statusMessage = "✅ Local transcription ready"
            }
        }
    }
    
    private func setupKeyboardShortcuts() {
        // Remove existing monitor
        removeKeyboardShortcuts()
        
        // Add local key monitoring for the app
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown]) { [weak self] event in
            guard let self = self else { return event }
            
            if self.handleKeyEvent(event) {
                return nil // Consume the event
            }
            return event // Let the event pass through
        }
        
        print("🎹 Keyboard shortcut setup: \(recordingShortcut)")
    }
    
    private func removeKeyboardShortcuts() {
        if let monitor = keyMonitor {
            NSEvent.removeMonitor(monitor)
            keyMonitor = nil
        }
    }
    
    private func handleKeyEvent(_ event: NSEvent) -> Bool {
        let modifiers = event.modifierFlags.intersection([.command, .shift, .option, .control])
        var shouldToggle = false
        
        switch recordingShortcut {
        case "Space":
            // Space bar (keyCode 49)
            shouldToggle = event.keyCode == 49 && modifiers.isEmpty
            
        case "⌘R":
            // Command + R (keyCode 15)
            shouldToggle = event.keyCode == 15 && modifiers == .command
            
        case "⌘⇧R":
            // Command + Shift + R (keyCode 15)
            shouldToggle = event.keyCode == 15 && modifiers == [.command, .shift]
            
        case "F1":
            // F1 key (keyCode 122)
            shouldToggle = event.keyCode == 122 && modifiers.isEmpty
            
        case "F12":
            // F12 key (keyCode 111)
            shouldToggle = event.keyCode == 111 && modifiers.isEmpty
            
        default:
            shouldToggle = false
        }
        
        if shouldToggle {
            print("🎹 Shortcut triggered: \(recordingShortcut) - keyCode: \(event.keyCode), modifiers: \(modifiers)")
            DispatchQueue.main.async { [weak self] in
                self?.statusMessage = "🎹 Shortcut activated!"
                self?.toggleRecording()
                
                // Reset status message after a moment
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    if !(self?.isRecording ?? false) {
                        self?.statusMessage = "Ready to record"
                    }
                }
            }
            return true // Consume the event
        }
        
        return false // Let the event pass through
    }
    
    func toggleRecording() {
        if isRecording {
            stopRecording()
        } else {
            startRecording()
        }
    }
    
    func startRecording() {
        guard !isRecording else { return }
        
        do {
            // Reset counters and text
            chunkCounter = 0
            realtimeText = ""
            
            // Create temporary file for recording
            let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            recordingURL = documentsPath.appendingPathComponent("recording_\(Date().timeIntervalSince1970).wav")
            
            let inputNode = audioEngine.inputNode
            let inputFormat = inputNode.outputFormat(forBus: 0)
            
            print("🎚️ Input format: \(inputFormat.sampleRate)Hz, \(inputFormat.channelCount) channels")
            
            // Use the input format directly for recording to avoid conversion issues
            audioFile = try AVAudioFile(forWriting: recordingURL!, settings: inputFormat.settings)
            
            print("📁 Recording with input format: \(inputFormat.sampleRate)Hz, \(inputFormat.channelCount) channels")
            
            // Install tap on input node with audio level monitoring
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: inputFormat) { [weak self] buffer, _ in
                guard let self = self, let audioFile = self.audioFile else { return }
                
                // Calculate audio level for monitoring
                let channelData = buffer.floatChannelData?[0]
                let channelDataCount = Int(buffer.frameLength)
                
                if let channelData = channelData, channelDataCount > 0 {
                    var rms: Float = 0
                    for i in 0..<channelDataCount {
                        let sample = channelData[i]
                        rms += sample * sample
                    }
                    rms = sqrt(rms / Float(channelDataCount))
                    
                    // Update audio level on main thread
                    DispatchQueue.main.async {
                        self.audioLevel = rms
                    }
                }
                
                do {
                    try audioFile.write(from: buffer)
                } catch {
                    print("⚠️ Error writing audio buffer: \(error)")
                }
            }
            
            // Start the audio engine
            try audioEngine.start()
            
            DispatchQueue.main.async {
                self.isRecording = true
                self.statusMessage = "🔴 Recording... speak now"
                self.transcriptionText = "🎤 Listening for speech..."
                self.realtimeText = "Speak now, text will appear with a short delay for accuracy..."
            }
            
            // Start periodic transcription for real-time display
            startPeriodicTranscription()
            
            // Start audio level monitoring
            startAudioLevelMonitoring()
            
            print("🎤 Started recording audio with real-time transcription and level monitoring")
            
        } catch {
            DispatchQueue.main.async {
                self.statusMessage = "Failed to start recording: \(error.localizedDescription)"
            }
            print("❌ Recording error: \(error)")
        }
    }
    
    private func startPeriodicTranscription() {
        // Update display with streaming text every 3 seconds for accuracy
        recordingTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { [weak self] _ in
            self?.processChunkForRealtimeDisplay()
        }
    }
    
    private func processChunkForRealtimeDisplay() {
        guard isRecording, let recordingURL = recordingURL else { return }
        
        chunkCounter += 1
        
        // Create a copy of current recording for chunk processing
        Task {
            do {
                // Create a temporary copy for chunk processing
                let tempURL = recordingURL.appendingPathExtension("chunk\(chunkCounter)")
                try FileManager.default.copyItem(at: recordingURL, to: tempURL)
                
                let chunkText = try await transcribeAudio(url: tempURL)
                
                // Clean up temp file
                try? FileManager.default.removeItem(at: tempURL)
                
                DispatchQueue.main.async {
                    if self.isRecording {  // Only update if still recording
                        if !chunkText.isEmpty && !chunkText.contains("No speech detected") {
                            self.realtimeText = chunkText
                            self.transcriptionText = "🎤 \(chunkText)"
                        }
                    }
                }
                
            } catch {
                print("⚠️ Chunk processing error: \(error)")
                // Don't show errors for chunk processing, just continue
            }
        }
    }
    
    func stopRecording() {
        guard isRecording else { return }
        
        // Stop the timer
        recordingTimer?.invalidate()
        recordingTimer = nil
        
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        
        DispatchQueue.main.async {
            self.isRecording = false
            self.isProcessing = true
            self.statusMessage = "Processing final transcription..."
            self.transcriptionText = "⏳ Finalizing transcription..."
        }
        
        print("⏹️ Stopped recording, processing final transcription...")
        
        // Process the final recorded audio
        if let recordingURL = recordingURL {
            print("📁 Audio file created at: \(recordingURL.path)")
            
            // Check file size
            do {
                let attributes = try FileManager.default.attributesOfItem(atPath: recordingURL.path)
                if let fileSize = attributes[.size] as? Int {
                    print("📊 Audio file size: \(fileSize) bytes")
                    if fileSize < 1000 {
                        print("⚠️ Warning: Audio file is very small, may not contain audio")
                    }
                }
            } catch {
                print("❌ Could not get file attributes: \(error)")
            }
            
            processAudio(url: recordingURL)
        } else {
            print("❌ No recording URL available")
            DispatchQueue.main.async {
                self.isProcessing = false
                self.statusMessage = "❌ No audio recorded"
                self.transcriptionText = "Error: No audio file created"
            }
        }
    }
    
    private func processAudio(url: URL) {
        Task {
            do {
                let transcription = try await transcribeAudio(url: url)
                
                DispatchQueue.main.async {
                    self.transcriptionText = transcription
                    self.isProcessing = false
                    self.statusMessage = "✅ Transcription complete"
                }
                
                print("✅ Transcription: \(transcription)")
                
                // Clean up temporary file
                try? FileManager.default.removeItem(at: url)
                
            } catch {
                DispatchQueue.main.async {
                    self.isProcessing = false
                    self.statusMessage = "❌ Transcription failed: \(error.localizedDescription)"
                    self.transcriptionText = "Error: \(error.localizedDescription)"
                }
                print("❌ Transcription error: \(error)")
            }
        }
    }
    
    private func transcribeAudio(url: URL) async throws -> String {
        switch selectedMethod {
        case .openAI:
            return try await transcribeWithOpenAI(url: url)
        case .coreML:
            return try await transcribeWithCoreML(url: url)
        }
    }
    
    private func transcribeWithOpenAI(url: URL) async throws -> String {
        guard !openAIAPIKey.isEmpty else {
            print("❌ No OpenAI API key provided")
            throw TranscriptionError.noAPIKey
        }
        
        print("🌐 Starting OpenAI transcription for file: \(url.lastPathComponent)")
        
        // Check file exists and has content
        guard FileManager.default.fileExists(atPath: url.path) else {
            print("❌ Audio file doesn't exist at: \(url.path)")
            throw TranscriptionError.apiError
        }
        
        do {
            let fileData = try Data(contentsOf: url)
            print("📊 Audio file size for OpenAI: \(fileData.count) bytes")
            if fileData.count < 100 {
                print("⚠️ Audio file too small for transcription")
                return "No audio detected"
            }
        } catch {
            print("❌ Could not read audio file: \(error)")
            throw TranscriptionError.apiError
        }
        
        // Create OpenAI transcription request
        var request = URLRequest(url: URL(string: "https://api.openai.com/v1/audio/transcriptions")!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(openAIAPIKey)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 30.0 // 30 second timeout
        
        // Create multipart form data
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        let httpBody = NSMutableData()
        
        // Add model parameter
        httpBody.append("--\(boundary)\r\n".data(using: .utf8)!)
        httpBody.append("Content-Disposition: form-data; name=\"model\"\r\n\r\n".data(using: .utf8)!)
        httpBody.append("whisper-1\r\n".data(using: .utf8)!)
        
        // Add file
        httpBody.append("--\(boundary)\r\n".data(using: .utf8)!)
        httpBody.append("Content-Disposition: form-data; name=\"file\"; filename=\"audio.wav\"\r\n".data(using: .utf8)!)
        httpBody.append("Content-Type: audio/wav\r\n\r\n".data(using: .utf8)!)
        httpBody.append(try Data(contentsOf: url))
        httpBody.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = httpBody as Data
        
        print("🌐 Sending request to OpenAI...")
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            print("❌ Invalid response from OpenAI")
            throw TranscriptionError.apiError
        }
        
        print("📡 OpenAI response status: \(httpResponse.statusCode)")
        
        if httpResponse.statusCode != 200 {
            if let errorData = String(data: data, encoding: .utf8) {
                print("❌ OpenAI error response: \(errorData)")
            }
            throw TranscriptionError.apiError
        }
        
        do {
            let result = try JSONDecoder().decode(OpenAITranscriptionResponse.self, from: data)
            let transcribedText = result.text.trimmingCharacters(in: .whitespacesAndNewlines)
            print("✅ OpenAI transcription result: '\(transcribedText)'")
            return transcribedText.isEmpty ? "No speech detected" : transcribedText
        } catch {
            print("❌ Failed to decode OpenAI response: \(error)")
            if let responseString = String(data: data, encoding: .utf8) {
                print("📄 Raw response: \(responseString)")
            }
            throw TranscriptionError.apiError
        }
    }
    
    private func transcribeWithCoreML(url: URL) async throws -> String {
        do {
            print("🧠 Starting CoreML transcription for file: \(url.lastPathComponent)")
            
            // Ensure WhisperKit is ready (lazy initialization)
            try await ensureWhisperKitReady()
            
            guard let whisperKit = whisperKit else {
                print("❌ WhisperKit not available")
                throw TranscriptionError.localTranscriptionFailed
            }
            
            print("🔄 Transcribing with WhisperKit...")
            
            // Use WhisperKit to transcribe the audio file
            let transcriptionResults = try await whisperKit.transcribe(audioPath: url.path)
            
            // Extract text from the results array
            let transcribedText = transcriptionResults.compactMap { $0.text }.joined(separator: " ")
            
            if transcribedText.isEmpty {
                return "No speech detected in audio"
            }
            
            print("✅ CoreML transcription: \(transcribedText)")
            return transcribedText.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
            
        } catch {
            print("❌ CoreML transcription failed: \(error)")
            throw TranscriptionError.localTranscriptionFailed
        }
    }
}

struct OpenAITranscriptionResponse: Codable {
    let text: String
}

enum TranscriptionError: Error, LocalizedError {
    case noAPIKey
    case apiError
    case localTranscriptionFailed
    
    var errorDescription: String? {
        switch self {
        case .noAPIKey:
            return "OpenAI API key not configured"
        case .apiError:
            return "OpenAI API request failed"
        case .localTranscriptionFailed:
            return "Local transcription failed"
        }
    }
}