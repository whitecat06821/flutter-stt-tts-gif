# SignLanguage MVP App

A professional Flutter application that combines Speech-to-Text (STT), Text-to-Speech (TTS), and dynamic GIF generation with bilingual support (English/Arabic). This MVP (Minimum Viable Product) demonstrates the core functionality of a sign language assistance app.

## 🌟 Features

### Core Functionality
- **Speech Recognition (STT)**: Convert spoken words to text in real-time
- **Text-to-Speech (TTS)**: Play back transcribed text with natural voice
- **Dynamic GIF Generation**: Automatically fetch relevant GIFs based on spoken content
- **No Duplicate GIFs**: Smart system to avoid showing the same GIF repeatedly

### User Experience
- **Professional Modern UI**: Beautiful gradient design with smooth animations
- **Bilingual Support**: Full English and Arabic language support
- **Permission Management**: User-friendly microphone permission request
- **Real-time Feedback**: Visual indicators for recording and playback states
- **Responsive Design**: Optimized for various screen sizes

### Technical Features
- **State Management**: Provider pattern for efficient state handling
- **Animation System**: Smooth transitions and micro-interactions
- **Network Integration**: GIPHY API integration for GIF content
- **Platform Support**: Android, iOS, Web, Windows, macOS, Linux

## 🚀 How It Works

1. **App Launch**: User sees microphone permission request modal
2. **Permission Grant**: User grants microphone access
3. **Recording**: Tap the microphone button to start speech recognition
4. **Processing**: App converts speech to text and fetches relevant GIFs
5. **Playback**: TTS reads the transcribed text aloud
6. **Visual Feedback**: Centered avatar displays contextually relevant GIFs
7. **Language Toggle**: Switch between English and Arabic with one tap

## 🛠️ Setup & Installation

### Prerequisites
- Flutter SDK (3.8.1 or higher)
- Dart SDK (3.8.1 or higher)
- Android Studio / VS Code
- Android device or emulator (for mobile testing)

### Installation Steps

1. **Clone the project**
   ```bash
   git clone <repository-url>
   cd my_flutter_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   # For Android
   flutter run -d android
   
   # For Web
   flutter run -d chrome
   
   # For Windows
   flutter run -d windows
   ```

### Platform-Specific Setup

#### Android
- Minimum SDK: API 21 (Android 5.0)
- Permissions automatically added to manifest
- No additional configuration required

#### iOS
- iOS 11.0 or higher
- Add microphone usage description in Info.plist

#### Web
- Modern browser with microphone support
- HTTPS required for microphone access

## 📱 App Structure

```
lib/
├── main.dart              # Main app entry point
├── models/                # Data models (if needed)
├── services/              # Business logic services
├── widgets/               # Reusable UI components
└── utils/                 # Utility functions
```

## 🔧 Dependencies

### Core Dependencies
- `speech_to_text: ^6.6.2` - Speech recognition
- `flutter_tts: ^3.8.5` - Text-to-speech
- `provider: ^6.1.5` - State management
- `http: ^1.5.0` - Network requests

### UI Dependencies
- `flutter_animate: ^4.5.2` - Animations
- `google_fonts: ^6.3.0` - Typography
- `lottie: ^3.3.1` - Advanced animations
- `cached_network_image: ^3.4.1` - Image caching

### Utility Dependencies
- `permission_handler: ^11.4.0` - Permission management
- `giphy_picker: ^3.0.2` - GIF integration
- `flutter_localizations` - Internationalization

## 🎨 UI Components

### Design System
- **Color Palette**: Modern gradient from indigo to pink
- **Typography**: Poppins font family for readability
- **Spacing**: Consistent 8px grid system
- **Shadows**: Subtle depth with opacity-based shadows

### Key Components
- **Permission Modal**: Clean, informative permission request
- **Recording Button**: Animated microphone with pulse effect
- **GIF Avatar**: Circular container with dynamic content
- **Language Toggle**: Elegant icon button for language switching

## 🌐 API Integration

### GIPHY API
- **Endpoint**: `https://api.giphy.com/v1/gifs/search`
- **API Key**: Public beta key (dc6zaTOxFJmzC)
- **Rate Limit**: 1000 requests per hour
- **Content Filtering**: G-rated content only

### API Features
- **Smart Search**: Contextual GIF selection based on speech
- **Duplicate Prevention**: Tracks used GIFs to avoid repetition
- **Fallback System**: Handles API failures gracefully

## 📊 Performance Features

- **Efficient State Management**: Minimal rebuilds with Provider
- **Image Caching**: Fast GIF loading with cached_network_image
- **Memory Management**: Proper disposal of controllers and listeners
- **Network Optimization**: Efficient API calls with error handling

## 🔒 Security & Privacy

- **Permission-Based Access**: Only requests necessary permissions
- **Local Processing**: Speech processing happens locally when possible
- **Secure API Calls**: HTTPS-only network requests
- **User Control**: Users can revoke permissions at any time

## 🧪 Testing

### Manual Testing
1. **Permission Flow**: Test microphone permission request
2. **Speech Recognition**: Test with various accents and languages
3. **GIF Generation**: Verify relevant GIF selection
4. **Language Switching**: Test English/Arabic toggle
5. **Error Handling**: Test network failures and edge cases

### Automated Testing
```bash
# Run unit tests
flutter test

# Run integration tests
flutter test integration_test/
```

## 🚀 Deployment

### Build Commands
```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# Web
flutter build web --release

# Windows
flutter build windows --release
```

### Release Checklist
- [ ] Update version in pubspec.yaml
- [ ] Test on all target platforms
- [ ] Verify permissions work correctly
- [ ] Check API rate limits
- [ ] Test offline scenarios

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

### Common Issues
- **Microphone not working**: Check device permissions
- **GIFs not loading**: Verify internet connection
- **Speech recognition fails**: Ensure clear audio input

### Getting Help
- Create an issue on GitHub
- Check Flutter documentation
- Review speech_to_text and flutter_tts packages

## 🔮 Future Enhancements

- [ ] Offline GIF library
- [ ] Custom voice selection
- [ ] Speech emotion detection
- [ ] Multi-language support expansion
- [ ] Cloud sync for user preferences
- [ ] Advanced GIF categorization
- [ ] Voice command system
- [ ] Social sharing features

---

**Built with ❤️ using Flutter**

*Last updated: August 2025*
