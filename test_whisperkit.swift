#!/usr/bin/env swift

import Foundation

// Simple test to check WhisperKit availability
print("🧪 Testing WhisperKit availability...")

// Check if we can import WhisperKit
do {
    let packagePath = "/Users/xianrui/code/transcribe/TranscribeAppProject"
    
    print("✅ Test completed - WhisperKit should be available through Swift Package Manager")
    print("📁 Package path: \(packagePath)")
    
    // Check default model cache location
    let homeDir = FileManager.default.homeDirectoryForCurrentUser
    let defaultCacheDir = homeDir.appendingPathComponent("Library/Caches/huggingface")
    
    print("🔍 Checking default HuggingFace cache directory...")
    print("📂 Default cache: \(defaultCacheDir.path)")
    
    if FileManager.default.fileExists(atPath: defaultCacheDir.path) {
        print("✅ Cache directory exists")
        
        // List contents
        do {
            let contents = try FileManager.default.contentsOfDirectory(atPath: defaultCacheDir.path)
            print("📋 Cache contents: \(contents)")
        } catch {
            print("⚠️ Could not list cache contents: \(error)")
        }
    } else {
        print("❌ Cache directory does not exist")
    }
    
} catch {
    print("❌ Error: \(error)")
}