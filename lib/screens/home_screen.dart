import 'package:flutter/material.dart';
import '../widgets/stat_chip.dart';
import '../data/seaweed_data.dart';

class HomeScreen extends StatelessWidget {
  final Animation<double> iconAnimation;

  const HomeScreen({super.key, required this.iconAnimation});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // compute extra bottom padding so footer isn't hidden by FAB / bottom nav
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final bottomPadding = 28 + kBottomNavigationBarHeight + 90 + bottomInset;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE0F2F1), Colors.white],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            // extra bottom padding added so the bottom content is visible when scrolled
            padding: EdgeInsets.fromLTRB(24, 28, 24, bottomPadding),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - kBottomNavigationBarHeight,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.topCenter,
                      child: ScaleTransition(
                        scale: iconAnimation,
                        child: const Icon(
                          Icons.spa_outlined,
                          size: 120,
                          color: Color(0xFF10b981),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Engaging headline
                    Text(
                      'Instant Seaweed ID \n Know Your Algae in Seconds',
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF064e3b),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),

                    // More engaging subhead
                    Text(
                      'Snap a photo or upload an image and our AI will identify seaweed species, provide care notes, and suggest next steps, perfect for farmers, researchers, and coastal enthusiasts.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black87.withOpacity(0.9),
                        height: 1.45,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),

                    // CTA/Feature card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(26),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.teal.shade500, Colors.teal.shade800],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: 12,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.camera_alt_rounded,
                            size: 64,
                            color: Colors.white,
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Ready to Classify?',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Tap the button below to take a photo or upload from your gallery. Fast, accurate, and easy to use.',
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.white70,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Quick stats / features
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        StatChip(
                          icon: Icons.bolt,
                          label: 'Instant Results  ',
                          color: Colors.teal,
                        ),
                        StatChip(
                          icon: Icons.menu_book,
                          label: '${SEAWEED_DATA.length} Species  ',
                          color: Colors.teal,
                        ),
                        StatChip(
                          icon: Icons.shield,
                          label: 'Trusted Models',
                          color: Colors.teal,
                        ),
                      ],
                    ),

                    const SizedBox(height: 26),

                    // How it works section
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'How it works',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: const [
                                Icon(Icons.photo_camera, color: Colors.teal),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '1. Capture or upload a clear photo of the seaweed.',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: const [
                                Icon(Icons.science, color: Colors.teal),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '2. Our AI analyzes morphology and texture to suggest matches.',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: const [
                                Icon(Icons.book, color: Colors.teal),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '3. View species info, habitat notes, and next steps.',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Tips / best practices
                    Text(
                      'Pro tips',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '• Take photos in natural light.\n'
                      '• Capture in a good angle for better accuracy.\n'
                      '• Avoid blurry or heavily shadowed images.',
                      style: TextStyle(fontSize: 14, color: Colors.black87),
                    ),

                    // remove Spacer (which pushes footer under FAB/nav); use small gap instead
                    const SizedBox(height: 12),

                    // Footer
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      child: Column(
                        children: [
                          Text(
                            'Made with care • Seaweed Classifier AI',
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'App version 1.2.3',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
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
