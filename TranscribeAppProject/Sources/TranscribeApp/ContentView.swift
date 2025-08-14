import SwiftUI
import AppKit

// Simple ContentView for now
struct ContentView: View {
    @StateObject private var audioManager = AudioManager()
    @EnvironmentObject private var appState: AppState
    @State private var showSettings = false
    
    var body: some View {
        VStack(spacing: 30) {
            // Header
            Text("Live Transcription")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            // Status
            Text(audioManager.statusMessage)
                .foregroundColor(audioManager.isRecording ? .red : .green)
                .font(.headline)
            
            // Recording button
            Button(action: {
                audioManager.toggleRecording()
            }) {
                HStack {
                    Image(systemName: audioManager.isRecording ? "stop.fill" : "mic.fill")
                    Text(audioManager.isRecording ? "Stop Recording" : "Start Recording")
                }
                .padding()
                .background(audioManager.isRecording ? .red : .blue)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
            .disabled(audioManager.isProcessing)
            
            // Transcription display
            ScrollView {
                Text(audioManager.transcriptionText.isEmpty ? "Press the record button to start transcribing..." : audioManager.transcriptionText)
                    .textSelection(.enabled)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(minHeight: 200)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(10)
            
            // Method selection
            HStack {
                Text("Method:")
                Picker("Method", selection: $audioManager.selectedMethod) {
                    ForEach(AudioManager.TranscriptionMethod.allCases, id: \.self) { method in
                        Text(method.rawValue).tag(method)
                    }
                }
                .pickerStyle(.menu)
            }
            
            // API Key input for OpenAI
            if audioManager.selectedMethod == .openAI {
                HStack {
                    Text("API Key:")
                    SecureField("Enter OpenAI API Key", text: $audioManager.openAIAPIKey)
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 300)
                }
            }
            
            // Test and Settings buttons
            HStack {
                Button("Test Transcription") {
                    audioManager.testTranscription()
                }
                .buttonStyle(.bordered)
                
                Button("Settings") {
                    showSettings = true
                }
                .buttonStyle(.bordered)
            }
        }
        .padding()
        .sheet(isPresented: $showSettings) {
            SettingsView(audioManager: audioManager)
        }
        .onReceive(NotificationCenter.default.publisher(for: .toggleRecording)) { _ in
            audioManager.toggleRecording()
        }
        .onReceive(NotificationCenter.default.publisher(for: .showSettings)) { _ in
            showSettings = true
        }
    }
}

// Simple Settings View
struct SettingsView: View {
    @ObservedObject var audioManager: AudioManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Settings")
                .font(.title)
                .fontWeight(.bold)
            
            // Method selection
            VStack(alignment: .leading, spacing: 10) {
                Text("Transcription Method")
                    .font(.headline)
                
                Picker("Method", selection: $audioManager.selectedMethod) {
                    ForEach(AudioManager.TranscriptionMethod.allCases, id: \.self) { method in
                        Text(method.rawValue)
                    }
                }
                .pickerStyle(.menu)
            }
            
            // API Key for OpenAI
            if audioManager.selectedMethod == .openAI {
                VStack(alignment: .leading, spacing: 10) {
                    Text("OpenAI API Key")
                        .font(.headline)
                    
                    SecureField("Enter API Key", text: $audioManager.openAIAPIKey)
                        .textFieldStyle(.roundedBorder)
                }
            }
            
            // Keyboard shortcut
            VStack(alignment: .leading, spacing: 10) {
                Text("Recording Shortcut")
                    .font(.headline)
                
                Picker("Shortcut", selection: $audioManager.recordingShortcut) {
                    Text("Space").tag("Space")
                    Text("⌘R").tag("⌘R")
                    Text("⌘⇧R").tag("⌘⇧R")
                    Text("F1").tag("F1")
                    Text("F12").tag("F12")
                }
                .pickerStyle(.menu)
            }
            
            Spacer()
            
            // Close button
            HStack {
                Spacer()
                Button("Close") {
                    audioManager.saveSettings()
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(width: 400, height: 350)
    }
}