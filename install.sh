#!/bin/bash

echo "🎤 Installing Transcribe App (Native macOS)..."

# Check if we're on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo "❌ This app is designed for macOS only."
    exit 1
fi

# Check for Xcode command line tools
if ! command -v xcodebuild &> /dev/null; then
    echo "📱 Xcode command line tools required. Installing..."
    xcode-select --install
    echo "⏳ Please complete the Xcode command line tools installation and run this script again."
    exit 1
fi

# Check if Python 3 is installed
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 is required but not installed. Installing via Homebrew..."
    
    if ! command -v brew &> /dev/null; then
        echo "📦 Installing Homebrew..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
    
    brew install python@3.11
fi

# Install Python dependencies for MLX Whisper
echo "🐍 Setting up Python environment for MLX Whisper..."
python3 -m pip install --upgrade pip

echo "📦 Installing MLX Whisper (Apple Silicon optimized)..."
python3 -m pip install mlx-whisper numpy torch

# Make Python script executable
chmod +x python/whisper_transcribe.py

echo ""
echo "🏗️  Testing the native macOS app..."
cd TranscribeAppProject
if swift build --quiet; then
    echo "✅ App builds successfully!"
else
    echo "⚠️  Build test failed, but you can still run with swift run"
fi
cd ..

echo ""
echo "✅ Setup complete!"
echo ""
echo "🎯 How to run the app:"
echo "   Method 1: ./run.sh"
echo "   Method 2: cd TranscribeAppProject && swift run"
echo "   Method 3: Open TranscribeAppProject in Xcode and build (⌘+R)"
echo ""
echo "📋 First time setup:"
echo "   • Grant microphone permissions when prompted"
echo "   • Choose transcription method in Settings"
echo ""
echo "💡 Features:"
echo "- Native macOS app with SwiftUI interface"
echo "- Choose between OpenAI API or local MLX Whisper"
echo "- OpenAI API: Configure your API key in Settings"
echo "- Local Whisper: Uses whisper-large-v3-turbo model (Apple Silicon optimized)"
echo "- Audio processing happens locally for privacy"
echo ""
echo "🔧 Optional: Set up OpenAI API key"
echo "   1. Get your API key from https://platform.openai.com/api-keys"
echo "   2. Configure it in the app's Settings panel"
echo ""
echo "📋 To pre-download Whisper models:"
echo "   python3 -c \"import mlx_whisper; mlx_whisper.transcribe('', path_or_hf_repo='mlx-community/whisper-large-v3-turbo')\""