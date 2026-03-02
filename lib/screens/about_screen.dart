import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Widget _title(String text) => Text(
    text,
    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
  );
  Widget _body(String text) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(text, style: const TextStyle(fontSize: 16, height: 1.6)),
  );

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final theme = Theme.of(context);

    // compute extra bottom padding so footer isn't hidden by FAB / bottom nav
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final bottomPadding = 28 + kBottomNavigationBarHeight + 90 + bottomInset;

    return SingleChildScrollView(
      // extra bottom padding added so the bottom content is visible when scrolled
      padding: EdgeInsets.fromLTRB(24, 24, 24, bottomPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'About',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF10b981),
            ),
          ),
          const Divider(height: 40, thickness: 2, color: Colors.teal),

          _title('Vision & Mission'),
          _body(
            'Bridging marine biology and sustainable aquaculture. We empower coastal communities, researchers, and hobbyists with a fast, reliable tool to identify seaweed species and make informed decisions for cultivation, conservation, and consumption.',
          ),
          const SizedBox(height: 18),

          _title('Why it matters'),
          _body(
            'Accurate species identification helps protect ecosystems, improves crop yields for seaweed farmers, and supports scientific monitoring. Our app makes this knowledge accessible, no expertise required.',
          ),
          const SizedBox(height: 24),

          _title('How It Works'),
          _body(
            'Snap a clear photo or upload an image → the on-device AI analyzes texture, color, and structure → you receive probable matches, habitat notes, edibility guidance, and suggested next steps.',
          ),
          const SizedBox(height: 24),

          _title('Key Benefits'),
          _body(
            '• Fast, on-device processing for offline use\n'
            '• Practical tips and habitat info alongside identification\n'
            '• Designed for farmers, educators, researchers, and enthusiasts\n'
            '• Privacy-first: images are kept local unless you choose to share',
          ),
          const SizedBox(height: 24),

          _title('Technologies'),
          _body(
            '• Flutter (Dart) — cross-platform UI framework\n'
            '• Material Design — core UI patterns and widgets\n'
            '• tflite_flutter — on-device TensorFlow Lite inference\n'
            '• image_picker — camera and gallery image input\n'
            '• image — image processing and manipulation\n'
            '• path_provider & path — file storage and path utilities\n'
            '• shared_preferences — local key/value storage\n'
            '• cupertino_icons — iOS-style icons asset\n'
            '• App assets: assets/images/ and assets/models/seaweed_model.tflite\n'
            '• Native toolchains: Android (Gradle), iOS (Xcode), Windows/macOS/Linux support',
          ),
          const SizedBox(height: 24),

          _title('Get Involved'),
          _body(
            'Help us improve, by sharing feedback, contributing photos, or suggesting features. Your contributions make the model better for everyone.',
          ),
          const SizedBox(height: 24),

          _title('Privacy & Safety'),
          _body(
            'We prioritize user privacy. Images stay on your device by default; you control what to share. Always follow local guidelines when harvesting or interacting with marine life.',
          ),
          const SizedBox(height: 40),

          const Text(
            'Developed with passion by:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          const Text(
            'Rom John Corbita Jucutan\nKenneth Casio Huraño',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(255, 0, 0, 0),
            ),
          ),
          const SizedBox(height: 18),

          // Contact / Footer
          Text(
            'Contact & Support',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'For feedback or collaboration: seaweedclassifierai@gmail.com',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
