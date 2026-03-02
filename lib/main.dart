import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/classification_screen.dart';
import 'screens/species_screen.dart';
import 'screens/about_screen.dart';
import 'screens/home_screen.dart';

void main() => runApp(const SeaweedClassifierApp());

const String _kFirstLaunchKey = 'has_seen_get_started';

class SeaweedClassifierApp extends StatefulWidget {
  const SeaweedClassifierApp({super.key});

  @override
  State<SeaweedClassifierApp> createState() => _SeaweedClassifierAppState();
}

class _SeaweedClassifierAppState extends State<SeaweedClassifierApp>
    with TickerProviderStateMixin {
  // Loading text that changes over time
  String _loadingText = 'Initializing app...';

  bool _isFirstLaunch = true;
  bool _isChecking = true;
  bool _showSplash = false;
  bool _showPremiumLoading = false;
  int _currentIndex = 0;

  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;
  late AnimationController _progressCtrl;
  late PageController _pageCtrl;

  @override
  void initState() {
    super.initState();

    _pageCtrl = PageController(initialPage: _currentIndex);

    // Pulsing logo animation (breathes in/out)
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(
      begin: 1.0,
      end: 1.15,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    // Progress controller (not used for timing, just visual)
    _progressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..addListener(() => setState(() {}));

    _checkFirstLaunch();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _progressCtrl.dispose();
    _pageCtrl.dispose();
    super.dispose();
  }

  // Check if user has opened the app before
  Future<void> _checkFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeen = prefs.getBool(_kFirstLaunchKey) ?? false;

    setState(() {
      _isFirstLaunch = !hasSeen;
      _isChecking = false;
    });

    // Always show premium-style loading screen first
    _startPremiumLoading();
  }

  // Beautiful staged loading sequence
  void _startLoadingSequence() async {
    setState(() => _loadingText = 'Initializing app...');
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    setState(() => _loadingText = "Getting AI ready for Identification...");
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    setState(() => _loadingText = "AI ready for Identification");
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    setState(
      () => _loadingText = _isFirstLaunch ? "Welcome!" : "Welcome back!",
    );
    await Future.delayed(const Duration(milliseconds: 1500));
    _handleLoadingComplete();
  }

  void _startPremiumLoading() {
    setState(() => _showPremiumLoading = true);
    _startLoadingSequence();
  }

  void _handleLoadingComplete() {
    if (!mounted) return;

    if (_isFirstLaunch) {
      // First time user → Show "Get Started" screen
      setState(() {
        _showPremiumLoading = false;
        _showSplash = true;
      });
    } else {
      // Returning user → Go directly to Home
      setState(() => _showPremiumLoading = false);
    }
    _progressCtrl.reset();
  }

  Future<void> _onGetStarted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kFirstLaunchKey, true);

    setState(() {
      _isFirstLaunch = false;
      _showSplash = false;
    });
  }

  // Image picker bottom sheet
  Future<void> _pickAndClassify(BuildContext context) async {
    final picker = ImagePicker();
    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      backgroundColor: Colors.white,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Select Image Source',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF064e3b),
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(
                Icons.photo_library,
                size: 32,
                color: Colors.teal,
              ),
              title: const Text(
                'Choose from Gallery',
                style: TextStyle(fontSize: 18),
              ),
              onTap: () async {
                Navigator.pop(context);
                final file = await picker.pickImage(
                  source: ImageSource.gallery,
                  maxWidth: 1800,
                  imageQuality: 90,
                );
                if (file != null && context.mounted) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ClassificationScreen(imageFile: File(file.path)),
                    ),
                  );
                }
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.camera_alt,
                size: 32,
                color: Colors.teal,
              ),
              title: const Text('Take a Photo', style: TextStyle(fontSize: 18)),
              onTap: () async {
                Navigator.pop(context);
                final file = await picker.pickImage(
                  source: ImageSource.camera,
                  maxWidth: 1800,
                  imageQuality: 90,
                );
                if (file != null && context.mounted) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ClassificationScreen(imageFile: File(file.path)),
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // First-time user welcome screen
  Widget _buildSplashScreen() {
    final mq = MediaQuery.of(context);
    final width = mq.size.width;
    final height = mq.size.height;
    final horizontalPadding = max(16.0, width * 0.06);
    final imageSize = min(220.0, height * 0.28);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 18,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: height - mq.padding.vertical - 36,
            ),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 30),
                  Text(
                    'SEAWEED CLASSIFIER AI',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: max(20.0, width * 0.065),
                      fontWeight: FontWeight.bold,
                      color: Colors.teal.shade800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'AI-Powered Identification',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: max(14.0, width * 0.04),
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 150),

                  // Logo
                  Center(
                    child: ScaleTransition(
                      scale: _pulseAnim,
                      child: Image.asset(
                        'assets/images/log.png',
                        height: imageSize,
                        width: imageSize,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Flexible spacer: pushes button down on larger screens but allows content to scroll on small screens
                  const Spacer(),

                  // Get Started button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _onGetStarted,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.teal.shade600,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 10,
                      ),
                      child: Text(
                        'Get Started',
                        style: TextStyle(
                          fontSize: max(16.0, width * 0.045),
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Feature bullets
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCheckRow(
                        Icons.check_circle,
                        'Explore coastal life with instant, on‑device AI.',
                        width,
                      ),
                      const SizedBox(height: 8),
                      _buildCheckRow(
                        Icons.check_circle,
                        'Snap or upload a photo to get species names, habitat notes, and practical handling tips.',
                        width,
                      ),
                      const SizedBox(height: 8),
                      _buildCheckRow(
                        Icons.check_circle,
                        'Save scans to build a personal seaweed journal for farming, research, or beachcombing.',
                        width,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckRow(IconData icon, String text, double width) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.teal.shade700, size: max(18.0, width * 0.04)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            textAlign: TextAlign.justify,
            style: TextStyle(
              fontSize: max(12.0, width * 0.035),
              color: Colors.grey.shade700,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }

  // Beautiful teal gradient loading screen with dynamic text
  Widget _buildTealGradientLoading() {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D9488), Color(0xFF14B8A6), Color(0xFF5EEAD4)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/images/log.png', height: 200, width: 200),
                const SizedBox(height: 40),
                const Text(
                  "Seaweed Classifier AI",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'AI-Powered Identification',
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 80),
                const SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    strokeWidth: 4.0,
                  ),
                ),
                const SizedBox(height: 80),
                AnimatedOpacity(
                  opacity: 1.0,
                  duration: const Duration(milliseconds: 600),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      _loadingText,
                      style: const TextStyle(
                        fontSize: 19,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    if (_showSplash) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true),
        home: _buildSplashScreen(),
      );
    }

    if (_showPremiumLoading) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true),
        home: _buildTealGradientLoading(),
      );
    }

    // Main app with bottom navigation
    final pages = [
      HomeScreen(iconAnimation: _pulseAnim),
      const SpeciesScreen(),
      const AboutScreen(),
    ];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AI Seaweed Classifier',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: Builder(
        builder: (context) {
          return Scaffold(
            extendBody: true,
            appBar: AppBar(
              title: const Text(
                'AI Seaweed Classifier',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              backgroundColor: Colors.teal.shade700,
              foregroundColor: Colors.white,
              centerTitle: true,
            ),
            body: PageView(
              controller: _pageCtrl,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (idx) => setState(() => _currentIndex = idx),
              children: pages,
            ),
            floatingActionButton: _currentIndex == 0
                ? FloatingActionButton.extended(
                    onPressed: () => _pickAndClassify(context),
                    backgroundColor: Colors.teal.shade600,
                    elevation: 12,
                    icon: const Icon(Icons.camera_alt, size: 28),
                    label: const Text(
                      'Start Classification',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  )
                : null,
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerFloat,
            bottomNavigationBar: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              child: Container(
                height: 70,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.teal.shade600, Colors.teal.shade800],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 20,
                      offset: const Offset(0, -6),
                    ),
                  ],
                ),
                child: BottomNavigationBar(
                  currentIndex: _currentIndex,
                  onTap: (i) {
                    _pageCtrl.animateToPage(
                      i,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                    setState(() => _currentIndex = i);
                  },
                  selectedItemColor: Colors.white,
                  unselectedItemColor: Colors.white70,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  type: BottomNavigationBarType.fixed,
                  showSelectedLabels: false,
                  showUnselectedLabels: false,
                  selectedFontSize: 13,
                  unselectedFontSize: 12,
                  iconSize: 26,
                  items: const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.home_outlined),
                      activeIcon: Icon(Icons.home),
                      label: '',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.menu_book_outlined),
                      activeIcon: Icon(Icons.menu_book),
                      label: '',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.info_outline),
                      activeIcon: Icon(Icons.info),
                      label: '',
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
