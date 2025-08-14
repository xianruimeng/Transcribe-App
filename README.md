# 🎤 Live Transcription App

A native macOS application with **real-time voice transcription** featuring a beautiful SwiftUI interface and live text field that actively listens to your microphone. Choose between OpenAI's Whisper API or local MLX Whisper processing optimized for Apple Silicon.

## ✨ Features

- **🎤 Live Audio Recording**: Real-time microphone capture using AVAudioEngine
- **📝 Live Transcription Field**: Text appears in real-time as you speak
- **🎯 Dual Transcription Options**:
  - **OpenAI Whisper API**: Cloud-based, fast, requires internet & API key
  - **Local CoreML Whisper**: Offline, private, Neural Engine optimized
- **🎮 Interactive Interface**: 
  - Large animated recording button (blue/red states)
  - Live status indicators with color coding
  - Real-time progress feedback
- **⚙️ Smart Settings Panel**: Easy configuration for API keys and models
- **📋 Text Management**: Copy, clear, and manage transcribed text
- **🔒 Privacy First**: Local processing keeps audio on your device
- **🎨 Modern Design**: Native macOS SwiftUI interface

## 🚀 Quick Start

### Method 1: Direct Swift Execution (Fastest)
```bash
# Install dependencies
./install.sh

# Run the app directly
swift TranscribeApp.swift
```

### Method 2: Xcode Project (Recommended for development)
```bash
# Install dependencies
./install.sh

# Create Xcode project manually:
# 1. Open Xcode
# 2. File → New → Project → macOS → App
# 3. Product Name: TranscribeApp, Interface: SwiftUI
# 4. Replace generated files with our TranscribeApp.swift
# 5. Build and run (⌘+R)
```

### Method 3: Quick Run Script
```bash
./run_app.sh
```

## 📋 Requirements

- **macOS 13.0+** (Ventura or later)
- **Apple Silicon Mac** (M1/M2/M3) for local MLX Whisper
- **Xcode Command Line Tools** (installed automatically)
- **Python 3.8+** for local transcription
- **Microphone permissions** (granted on first run)

## ⚙️ Configuration

### Local CoreML Whisper Models
**Default**: `distil-large-v3-turbo` (600MB, optimized for Apple Silicon)

CoreML Features:
- **Native Apple Integration**: Uses CoreML framework for optimal performance
- **Neural Engine Acceleration**: Leverages Apple's specialized AI hardware
- **WhisperKit Framework**: Built by Argmax specifically for Apple devices
- **Distilled Model**: Smaller, faster while maintaining high accuracy
- **Memory Efficient**: 600MB model size with excellent performance

### OpenAI API Setup
1. Get an API key from [OpenAI Platform](https://platform.openai.com/api-keys)
2. Open the app and click **Settings**
3. Select **OpenAI API** as transcription method
4. Enter your API key in the **OpenAI** tab
5. Click **Save Settings**

### Settings Storage
- Settings are automatically saved in macOS UserDefaults
- No manual configuration files needed

## 🎮 Usage

### Starting the App
```bash
# Option 1: Quick run
./run.sh

# Option 2: Direct execution  
cd TranscribeAppProject && swift run

# Option 3: From Xcode (⌘+R)
```

### Real-time Transcription Workflow
1. **🎯 Launch**: App opens with live transcription interface
2. **⚙️ Configure**: Click "Settings" to choose transcription method
3. **🎤 Record**: Click large blue microphone button to start recording
4. **📝 Watch**: Text field shows "🎤 Listening..." in real-time
5. **⏹️ Stop**: Click red stop button to end recording  
6. **⏳ Process**: Text field shows "⏳ Processing transcription..."
7. **✅ Result**: Your speech appears as text in the field
8. **📋 Use**: Copy or clear the transcribed text

### Live Interface Elements
- **🎤 Animated Recording Button**: 
  - Blue (ready) → Red pulsing (recording)
  - Disabled during processing
- **📊 Status Indicator**: 
  - Green: Ready | Red: Recording | Orange: Processing
- **📝 Live Transcription Field**: 
  - Real-time status updates
  - Scrollable text area with selection
  - Copy/Clear buttons when text is ready
- **⚙️ Settings Panel**: Method selection and API configuration

### Transcription Methods
- **☁️ OpenAI API**: 
  - Fast cloud processing (~2-5 seconds)
  - Requires internet and API key
  - Costs ~$0.006/minute
- **🧠 Local CoreML Whisper**: 
  - Apple CoreML & Neural Engine optimized
  - Completely offline and private  
  - Free after model download
  - Faster than MLX with WhisperKit framework

## 🔧 Technical Details

### Audio Processing
- **Sample Rate**: 16kHz (Whisper optimized)
- **Format**: 16-bit PCM WAV
- **Channels**: Mono
- **Recording**: AVAudioEngine (native macOS)

### WhisperKit CoreML Integration
- Models downloaded from HuggingFace automatically
- Apple CoreML & Neural Engine acceleration
- Native Swift integration, no Python required
- Local processing preserves privacy
- No internet required after model download
- Optimized for Apple Silicon with distilled models

### Data Storage
- **Transcriptions**: In-memory during session
- **History**: Temporary, cleared on app restart
- **Settings**: macOS UserDefaults (persistent)

## 🛠️ Development

### Project Structure
```
transcribe/
├── TranscribeApp.swift          # Complete SwiftUI app
├── TranscribeApp/               # Modular Swift files
│   ├── TranscribeApp.swift      # App entry point
│   ├── ContentView.swift        # Main UI
│   ├── SettingsView.swift       # Settings panel
│   ├── AudioManager.swift       # Recording logic
│   └── AppState.swift           # State management
├── python/
│   ├── whisper_transcribe.py    # MLX Whisper bridge
│   └── requirements.txt         # Python dependencies
├── install.sh                   # Setup script
├── run_app.sh                   # Quick run script
└── README.md                    # Documentation
```

### Key Technologies
- **SwiftUI**: Native macOS interface
- **AVFoundation**: Audio recording
- **WhisperKit**: Apple CoreML optimized speech recognition
- **CoreML**: Apple's machine learning framework
- **OpenAI API**: Cloud transcription service

## 🐛 Troubleshooting

### Common Issues

**App won't start**:
```bash
# Check Swift installation
swift --version

# Install Xcode Command Line Tools
xcode-select --install
```

**Microphone permission denied**:
- System Settings → Privacy & Security → Microphone
- Enable permission for Terminal or the built app

**CoreML Whisper not working**:
- Models download automatically on first use
- Requires macOS 13.0+ with Apple Silicon (M1/M2/M3)
- Check internet connection for initial model download
- WhisperKit handles CoreML integration automatically

**Model download fails**:
- Check internet connection
- Models auto-download from HuggingFace on first use
- Try smaller models if download is slow

**OpenAI API errors**:
- Verify API key in Settings
- Check your OpenAI account has credits
- Ensure internet connectivity

### Performance Tips
- **Local CoreML**: `distil-large-v3-turbo` offers excellent speed/accuracy balance
- **Apple Silicon**: WhisperKit is optimized for M1/M2/M3 Neural Engine
- **First Run**: Initial model download may take a few minutes
- **API Usage**: OpenAI API is faster but costs ~$0.006/minute
- **Privacy**: Local processing keeps audio on your device

## 📝 License

MIT License - feel free to modify and distribute.

## 🤝 Contributing

Issues and pull requests welcome! This project offers opportunities for:
- **UI Improvements**: Enhance the SwiftUI interface
- **Additional Models**: Support more Whisper variants
- **Keyboard Shortcuts**: Add global hotkey support
- **Export Features**: Save transcriptions to different formats
- **Accessibility**: VoiceOver and accessibility improvements
- **Performance**: Optimize audio processing and model loading

## 🎯 Roadmap

- [ ] Global keyboard shortcuts
- [ ] Export to various formats (PDF, DOCX, etc.)
- [ ] Real-time transcription display
- [ ] Custom model fine-tuning support
- [ ] Integration with other productivity apps
- [ ] Voice commands for app control