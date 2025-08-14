#!/usr/bin/env swift

import Foundation

print("🚀 Quick Transcription Test Setup")
print("================================")
print("")
print("1. **Run the app**: swift run")
print("2. **Add API Key**: Enter your OpenAI API key in the text field")
print("3. **Test Method 1**: Click 'Test Transcription' button")
print("4. **Test Method 2**: Click 'Start Recording' -> speak -> click 'Stop Recording'")
print("")
print("🔍 **Debugging Steps**:")
print("- Check console output for detailed logs")
print("- Verify API key is entered correctly")
print("- Ensure microphone permissions are granted")
print("- Check if audio file is created with size > 1000 bytes")
print("")
print("📊 **Expected Timeline**:")
print("- Recording: Shows 'Recording... speak now'")
print("- Processing: Shows 'Processing final transcription...'")
print("- Result: Should show transcribed text within 5-10 seconds")
print("")
print("❌ **Common Issues**:")
print("- No API key = 'OpenAI API key not configured'")
print("- Empty audio = 'No audio detected'")
print("- File too small = Audio file < 1000 bytes")
print("- Network issue = API timeout or connection error")
print("")

// Check if there are any audio files in Documents for testing
let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
print("📁 Checking for test audio files in: \(documentsPath.path)")

do {
    let files = try FileManager.default.contentsOfDirectory(atPath: documentsPath.path)
    let audioFiles = files.filter { $0.hasSuffix(".wav") || $0.hasSuffix(".m4a") || $0.hasSuffix(".mp3") }
    
    if audioFiles.isEmpty {
        print("⚠️  No audio files found for testing")
        print("💡 Create test audio by recording in the app first")
    } else {
        print("✅ Found audio files for testing:")
        for file in audioFiles {
            let filePath = documentsPath.appendingPathComponent(file)
            let attributes = try? FileManager.default.attributesOfItem(atPath: filePath.path)
            let size = attributes?[.size] as? Int ?? 0
            print("   📄 \(file) (\(size) bytes)")
        }
    }
} catch {
    print("❌ Could not list files: \(error)")
}