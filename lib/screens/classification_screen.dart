// lib/screens/classification_screen.dart
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:seaweed_classifier/data/seaweed_data.dart';
import 'package:seaweed_classifier/screens/result_screen.dart';
import '../services/seaweed_classifier.dart';

class ClassificationScreen extends StatefulWidget {
  final File imageFile;

  const ClassificationScreen({super.key, required this.imageFile});

  @override
  State<ClassificationScreen> createState() => _ClassificationScreenState();
}

class _ClassificationScreenState extends State<ClassificationScreen>
    with TickerProviderStateMixin {
  bool _isClassifying = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _runClassification() async {
    if (_isClassifying) return;
    setState(() => _isClassifying = true);

    try {
      final classifier = SeaweedClassifier();
      await classifier.loadModel();

      final result = await classifier.classifyImage(widget.imageFile);
      final String scientificName = result['speciesName'] as String;
      final double confidence = result['confidence'] as double;

      // Resolve model scientific name to the exact SEAWEED_DATA key by matching
      // the 'scientific_name' field. This avoids mismatches caused by
      // slightly different display strings in SEAWEED_DATA keys.
      String displayKey;
      try {
        displayKey = SEAWEED_DATA.entries
            .firstWhere((e) => e.value['scientific_name'] == scientificName)
            .key;
      } catch (_) {
        // Fallback mapping for any labels that don't have a matching
        // 'scientific_name' entry in SEAWEED_DATA. Keep these in sync with
        // SEAWEED_DATA keys where possible.
        final Map<String, String> nameMapping = {
          'Caulerpa_lentillifera': 'Caulerpa lentillifera (lato or sea grapes)',
          'Kappaphycus_alvarezii': 'Kappaphycus alvarezii (cottonii or guso)',
          'Porphyra': 'Porphyra',
        };
        displayKey =
            nameMapping[scientificName] ?? scientificName.replaceAll('_', ' ');
      }

      final Map<String, String> speciesData = SEAWEED_DATA[displayKey] ?? {};

      if (!mounted) return;

      // CONFIDENCE < 80% → SHOW "UNKNOWN"
      if (confidence < 0.80) {
        Navigator.of(context).pushAndRemoveUntil(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => ResultScreen(
              imagePath: widget.imageFile.path,
              isLocalFile: true,
              speciesName: "Unknown Variety",
              commonName: "Not recognized",
              edibility: "Cannot determine safety",
              confidence: confidence,
              description:
                  "The object does not clearly match any of edible seaweed varieties.\n\nOR\n\nPlease take a clearer photo with good lighting and minimal background.",
            ),
            transitionsBuilder: (_, animation, ___, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
          (route) => route.isFirst,
        );
        return;
      }

      // CONFIDENCE ≥ 80% → SHOW REAL SEAWEED
      Navigator.of(context).pushAndRemoveUntil(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => ResultScreen(
            imagePath: widget.imageFile.path,
            isLocalFile: true,
            speciesName: displayKey,
            commonName:
                speciesData['common_name'] ??
                (displayKey.contains('Caulerpa')
                    ? 'Lato • Sea Grapes • Ar-arosep'
                    : displayKey.contains('Kappaphycus')
                    ? 'Guso • Red Seaweed'
                    : 'Nori • Gim • Laver'),
            edibility: speciesData['edibility'] ?? 'EDIBLE',
            confidence: confidence,
            description:
                speciesData['description'] ??
                'A beautiful and nutritious seaweed species.',
          ),
          transitionsBuilder: (_, animation, ___, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
        (route) => route.isFirst,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("AI Classification failed: $e"),
          backgroundColor: Colors.red.shade600,
        ),
      );
    } finally {
      if (mounted) setState(() => _isClassifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final bottomPadding = 28 + kBottomNavigationBarHeight + 90 + bottomInset;
    final screenHeight = MediaQuery.of(context).size.height;
    final maxImageHeight = min(screenHeight * 0.5, 420.0);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
        title: const Text('Classify Seaweed'),
        centerTitle: true,
        elevation: 0,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Image area (constrained to avoid overflow)
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: maxImageHeight,
                      maxWidth: min(constraints.maxWidth - 32, 720),
                    ),
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Hero(
                        tag: 'seaweed-image-${widget.imageFile.path}',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: Image.file(
                              widget.imageFile,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: Colors.grey.shade200,
                                child: const Center(
                                  child: Icon(Icons.broken_image),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Title + description
                Text(
                  'Image Ready!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF064e3b),
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  'Your photo is clear and ready. Tap below to run on-device AI classification.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey.shade700,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 20),

                // Run button
                SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: ElevatedButton.icon(
                    onPressed: _isClassifying ? null : _runClassification,
                    icon: _isClassifying
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Icon(Icons.auto_awesome, size: 28),
                    label: Text(
                      _isClassifying
                          ? 'Analyzing Image...'
                          : 'Run AI Classification',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal.shade600,
                      foregroundColor: Colors.white,
                      elevation: _isClassifying ? 4 : 12,
                      shadowColor: Colors.teal.withOpacity(0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(32),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Small helper / tip
                Text(
                  'Tip: take multiple angles for better accuracy.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),

                const SizedBox(height: 8),

                // Extra spacer so bottom FAB / nav don't overlap content
                SizedBox(height: bottomPadding / 2),
              ],
            ),
          );
        },
      ),
    );
  }
}
