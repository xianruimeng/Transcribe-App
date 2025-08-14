#!/usr/bin/env swift

import Foundation
import AVFoundation

// Simple transcription test
print("🎙️ Testing transcription functionality...")

// Create a simple test audio file
func createTestAudio() -> URL? {
    do {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let testAudioURL = documentsPath.appendingPathComponent("test_audio.wav")
        
        // Create a simple sine wave audio file for testing
        let sampleRate: Double = 16000
        let duration: Double = 1.0
        let frequency: Double = 440.0 // A4 note
        
        let frameCount = Int(sampleRate * duration)
        let audioFormat = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        
        let audioFile = try AVAudioFile(forWriting: testAudioURL, settings: audioFormat.settings)
        let audioBuffer = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: AVAudioFrameCount(frameCount))!
        
        // Generate sine wave
        for i in 0..<frameCount {
            let sample = sin(2.0 * Double.pi * frequency * Double(i) / sampleRate)
            audioBuffer.floatChannelData![0][i] = Float(sample)
        }
        audioBuffer.frameLength = AVAudioFrameCount(frameCount)
        
        try audioFile.write(from: audioBuffer)
        
        print("✅ Created test audio file: \(testAudioURL.path)")
        return testAudioURL
    } catch {
        print("❌ Failed to create test audio: \(error)")
        return nil
    }
}

// Test audio creation
if let testURL = createTestAudio() {
    print("🔊 Test audio file ready for transcription testing")
    print("📁 File location: \(testURL.path)")
    
    // Check file size
    do {
        let attributes = try FileManager.default.attributesOfItem(atPath: testURL.path)
        if let fileSize = attributes[.size] as? Int {
            print("📊 File size: \(fileSize) bytes")
        }
    } catch {
        print("⚠️ Could not get file attributes: \(error)")
    }
} else {
    print("❌ Failed to create test audio file")
}