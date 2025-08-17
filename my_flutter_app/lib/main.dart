import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
// import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => AppState(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SignLanguage MVP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        textTheme: ThemeData.light().textTheme,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('ar', 'SA'),
      ],
      home: const HomePage(),
    );
  }
}

class AppState extends ChangeNotifier {
  bool _isRecording = false;
  bool _isPlaying = false;
  String _transcribedText = '';
  String _currentGifUrl = '';
  Locale _currentLocale = const Locale('en', 'US');
  bool _hasPermission = false;
  final List<String> _usedGifs = [];
  
  bool get isRecording => _isRecording;
  bool get isPlaying => _isPlaying;
  String get transcribedText => _transcribedText;
  String get currentGifUrl => _currentGifUrl;
  Locale get currentLocale => _currentLocale;
  bool get hasPermission => _hasPermission;
  
  void setRecording(bool value) {
    _isRecording = value;
    notifyListeners();
  }
  
  void setPlaying(bool value) {
    _isPlaying = value;
    notifyListeners();
  }
  
  void setTranscribedText(String text) {
    _transcribedText = text;
    notifyListeners();
  }
  
  void setCurrentGifUrl(String url) {
    _currentGifUrl = url;
    notifyListeners();
  }
  
  void toggleLanguage() {
    _currentLocale = _currentLocale.languageCode == 'en' 
        ? const Locale('ar', 'SA') 
        : const Locale('en', 'US');
    notifyListeners();
  }
  
  void setPermission(bool value) {
    _hasPermission = value;
    notifyListeners();
  }
  
  void addUsedGif(String gifUrl) {
    _usedGifs.add(gifUrl);
  }
  
  bool isGifUsed(String gifUrl) {
    return _usedGifs.contains(gifUrl);
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _fadeController;
  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();
  bool _speechEnabled = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _initSpeech();
    _initTts();
    _checkPermission();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    super.dispose();
  }
  
  Future<void> _initSpeech() async {
    _speechEnabled = await _speechToText.initialize();
    setState(() {});
  }
  
  Future<void> _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
    
    _flutterTts.setStartHandler(() {
      context.read<AppState>().setPlaying(true);
    });
    
    _flutterTts.setCompletionHandler(() {
      context.read<AppState>().setPlaying(false);
    });
  }
  
  Future<void> _checkPermission() async {
    final status = await Permission.microphone.status;
    if (status.isGranted && mounted) {
      context.read<AppState>().setPermission(true);
    }
  }
  
  Future<void> _requestPermission() async {
    final status = await Permission.microphone.request();
    if (status.isGranted && mounted) {
      context.read<AppState>().setPermission(true);
      _fadeController.forward();
    }
  }
  
  Future<void> _startListening() async {
    if (!_speechEnabled) return;
    
    if (mounted) {
      context.read<AppState>().setRecording(true);
    }
    _pulseController.repeat(reverse: true);
    
    await _speechToText.listen(
      onResult: (result) {
        if (result.finalResult && mounted) {
          final text = result.recognizedWords;
          context.read<AppState>().setTranscribedText(text);
          _processTextAndGetGif(text);
          _speakText(text);
        }
      },
      localeId: context.read<AppState>().currentLocale.languageCode == 'ar' ? 'ar-SA' : 'en-US',
    );
  }
  
  Future<void> _stopListening() async {
    await _speechToText.stop();
    if (mounted) {
      context.read<AppState>().setRecording(false);
    }
    _pulseController.stop();
  }
  
  Future<void> _speakText(String text) async {
    final locale = context.read<AppState>().currentLocale;
    await _flutterTts.setLanguage(locale.languageCode == 'ar' ? 'ar-SA' : 'en-US');
    await _flutterTts.speak(text);
  }
  
  Future<void> _demoMode() async {
    // Demo mode - simulate speech recognition
    if (mounted) {
      // Set demo text
      context.read<AppState>().setTranscribedText('Hello World!');
      
      // Get and display a GIF
      await _processTextAndGetGif('Hello World!');
      
      // Speak the text
      await _speakText('Hello World!');
    }
  }
  
  Future<void> _processTextAndGetGif(String text) async {
    try {
      // Use GIPHY API to get relevant GIFs
      final apiKey = 'xUH7H58BVfIDqFH5PqsdLNTJHquHz3zf'; // Working API key
      final query = Uri.encodeComponent(text);
      final url = 'https://api.giphy.com/v1/gifs/search?api_key=$apiKey&q=$query&limit=50&rating=g';
      
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200 && mounted) {
        final data = json.decode(response.body);
        final gifs = data['data'] as List;
        
        if (gifs.isNotEmpty) {
          // Find a GIF that hasn't been used recently
          String selectedGifUrl = '';
          for (var gif in gifs) {
            final gifUrl = gif['images']['fixed_height']['url'];
            if (!context.read<AppState>().isGifUsed(gifUrl)) {
              selectedGifUrl = gifUrl;
              break;
            }
          }
          
          // If all GIFs are used, reset the used list and pick the first one
          if (selectedGifUrl.isEmpty && gifs.isNotEmpty) {
            selectedGifUrl = gifs[0]['images']['fixed_height']['url'];
            context.read<AppState>().addUsedGif(selectedGifUrl);
          }
          
          if (selectedGifUrl.isNotEmpty) {
            context.read<AppState>().setCurrentGifUrl(selectedGifUrl);
            context.read<AppState>().addUsedGif(selectedGifUrl);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        debugPrint('Error fetching GIF: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isArabic = appState.currentLocale.languageCode == 'ar';
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF6366F1),
              const Color(0xFF8B5CF6),
              const Color(0xFFEC4899),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                                             isArabic ? 'تطبيق لغة الإشارة MVP' : 'SignLanguage MVP',
                                             style: const TextStyle(
                         fontSize: 24,
                         fontWeight: FontWeight.w700,
                         color: Colors.white,
                       ),
                    ),
                    IconButton(
                      onPressed: () => appState.toggleLanguage(),
                      icon: Icon(
                        isArabic ? Icons.language : Icons.translate,
                        color: Colors.white,
                        size: 28,
                      ),
                                             style: IconButton.styleFrom(
                         backgroundColor: Colors.white.withValues(alpha: 0.2),
                         padding: const EdgeInsets.all(12),
                       ),
                    ),
                  ],
                ),
              ),
              
              const Spacer(),
              
              // Permission Modal
              if (!appState.hasPermission) ...[
                _buildPermissionModal(isArabic),
              ] else ...[
                // Main Content
                _buildMainContent(isArabic),
              ],
              
              const Spacer(),
              
              // Bottom Navigation
              _buildBottomNavigation(isArabic),
              
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildPermissionModal(bool isArabic) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30),
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
        child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.mic,
            size: 80,
            color: const Color(0xFF6366F1),
          ),
          const SizedBox(height: 20),
          Text(
            isArabic ? 'إذن الميكروفون مطلوب' : 'Microphone Permission Required',
                         style: const TextStyle(
               fontSize: 24,
               fontWeight: FontWeight.w600,
               color: Colors.black87,
             ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 15),
          Text(
            isArabic 
                ? 'يحتاج التطبيق إلى إذن الميكروفون للتعرف على الكلام وتحويله إلى نص'
                : 'The app needs microphone permission to recognize speech and convert it to text',
                         style: const TextStyle(
               fontSize: 16,
               color: Colors.black54,
             ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: _requestPermission,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  isArabic ? 'منح الإذن' : 'Grant Permission',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: _demoMode,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  isArabic ? 'تجربة' : 'Demo',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate(controller: _fadeController).fadeIn(duration: 800.ms);
  }
  
  Widget _buildMainContent(bool isArabic) {
    final appState = context.watch<AppState>();
    
    return Column(
      children: [
        // Transcribed Text
        if (appState.transcribedText.isNotEmpty) ...[
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 30),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Text(
              appState.transcribedText,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 30),
        ],
        
        // GIF Avatar
        Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.3),
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipOval(
            child: appState.currentGifUrl.isNotEmpty
                ? Image.network(
                    appState.currentGifUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: Colors.grey[300],
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    },
                  )
                : Container(
                    color: Colors.white.withValues(alpha: 0.1),
                    child: Icon(
                      Icons.gif,
                      size: 80,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
          ),
        ),
        
        const SizedBox(height: 30),
        
        // Demo Button (when no content)
        if (appState.transcribedText.isEmpty && appState.currentGifUrl.isEmpty) ...[
          ElevatedButton.icon(
            onPressed: _demoMode,
            icon: const Icon(Icons.play_circle_outline, color: Colors.white),
            label: Text(
              isArabic ? 'اضغط للتجربة' : 'Click to Demo',
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange.withValues(alpha: 0.8),
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
        
        // Recording Status
        if (appState.isRecording) ...[
            Text(
            isArabic ? 'جاري التسجيل...' : 'Recording...',
            style: const TextStyle(
              fontSize: 18,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
        ],
      ],
    );
  }
  
  Widget _buildBottomNavigation(bool isArabic) {
    final appState = context.watch<AppState>();
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Record Button
          GestureDetector(
            onTap: appState.isRecording ? _stopListening : _startListening,
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: appState.isRecording 
                        ? Colors.red 
                        : const Color(0xFF6366F1),
                    boxShadow: [
                      BoxShadow(
                        color: (appState.isRecording ? Colors.red : const Color(0xFF6366F1))
                            .withValues(alpha: 0.3),
                        blurRadius: appState.isRecording ? 20 : 10,
                        spreadRadius: appState.isRecording ? 5 : 0,
                      ),
                    ],
                  ),
                  child: Icon(
                    appState.isRecording ? Icons.stop : Icons.mic,
                    color: Colors.white,
                    size: 40,
                  ),
                );
              },
            ),
          ),
          
          // Demo Button
          IconButton(
            onPressed: _demoMode,
            icon: const Icon(
              Icons.play_circle_outline,
              color: Colors.white,
              size: 40,
            ),
            style: IconButton.styleFrom(
              backgroundColor: Colors.orange.withValues(alpha: 0.8),
              padding: const EdgeInsets.all(20),
            ),
          ),
          
          // Play Button
          if (appState.transcribedText.isNotEmpty)
            IconButton(
              onPressed: appState.isPlaying 
                  ? null 
                  : () => _speakText(appState.transcribedText),
              icon: Icon(
                appState.isPlaying ? Icons.pause : Icons.play_arrow,
                color: Colors.white,
                size: 40,
              ),
              style: IconButton.styleFrom(
                backgroundColor: appState.isPlaying 
                    ? Colors.grey.withValues(alpha: 0.5)
                    : Colors.white.withValues(alpha: 0.2),
                padding: const EdgeInsets.all(20),
              ),
            ),
        ],
      ),
    );
  }
}
