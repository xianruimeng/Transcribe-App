#!/bin/bash

echo "🎤 Transcribe App - Native macOS"
echo "================================"

# Check if we're on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo "❌ This app requires macOS"
    exit 1
fi

# Check Swift installation
if ! command -v swift &> /dev/null; then
    echo "❌ Swift not found. Install Xcode Command Line Tools:"
    echo "   xcode-select --install"
    exit 1
fi

echo "🚀 Starting Transcribe App..."
echo ""
echo "💡 Features:"
echo "   • Native macOS SwiftUI interface"
echo "   • Local MLX Whisper transcription (Apple Silicon optimized)"
echo "   • OpenAI API support"
echo "   • Real-time recording and transcription"
echo ""
echo "⏳ Building and launching GUI app..."
echo "   (The app window will open after build completes)"
echo ""

cd TranscribeAppProject
swift run