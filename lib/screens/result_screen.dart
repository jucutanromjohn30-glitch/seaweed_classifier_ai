// lib/screens/result_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class ResultScreen extends StatefulWidget {
  final String imagePath;
  final bool isLocalFile;
  final String speciesName;
  final String commonName;
  final String edibility;
  final double confidence;
  final String description;

  const ResultScreen({
    super.key,
    required this.imagePath,
    this.isLocalFile = true,
    required this.speciesName,
    required this.commonName,
    required this.edibility,
    required this.confidence,
    required this.description,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late String _imagePath;
  bool _isSaved = false;

  @override
  void initState() {
    super.initState();
    _imagePath = widget.imagePath;
  }

  String _getSafeName(String name) => name.replaceAll(RegExp(r'[^\w\-]'), '_');

  Future<void> _saveImage() async {
    if (_isSaved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Image already saved!'),
          duration: Duration(milliseconds: 800),
        ),
      );
      return;
    }

    try {
      final appDocDir = await getApplicationDocumentsDirectory();
      final speciesDir = Directory(
        '${appDocDir.path}/saved_seaweed/${_getSafeName(widget.speciesName)}',
      );
      await speciesDir.create(recursive: true);

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = '${_getSafeName(widget.speciesName)}_$timestamp.jpg';
      final savedPath = '${speciesDir.path}/$fileName';

      await File(_imagePath).copy(savedPath);
      setState(() => _isSaved = true);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved as $fileName'),
          duration: const Duration(milliseconds: 800),
          backgroundColor: Colors.teal.shade700,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Save failed: $e'),
          duration: const Duration(milliseconds: 800),
        ),
      );
    }
  }

  // Save button only enabled for real + edible seaweeds
  bool get _canSave =>
      widget.speciesName != "Unknown Variety" &&
      widget.edibility.contains('EDIBLE') &&
      !_isSaved;

  @override
  Widget build(BuildContext context) {
    final bool isUnknown = widget.speciesName == "Unknown Variety";
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final bottomPadding = 28 + kBottomNavigationBarHeight + 90 + bottomInset;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: isUnknown
            ? Colors.orange.shade700
            : Colors.teal.shade700,
        foregroundColor: Colors.white,
        title: const Text('Classification Result'),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              _isSaved ? Icons.check_circle : Icons.save,
              color: _canSave ? Colors.white : Colors.white.withOpacity(0.4),
            ),
            tooltip: _canSave
                ? 'Save scan'
                : 'Only edible seaweeds can be saved',
            onPressed: _canSave ? _saveImage : null,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Hero(
              tag: 'classifiedImage',
              child: Card(
                elevation: 12,
                shadowColor: isUnknown
                    ? Colors.orange.withOpacity(0.4)
                    : Colors.teal.withOpacity(0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: widget.isLocalFile
                      ? Image.file(
                          File(widget.imagePath),
                          height: 320,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        )
                      : Image.network(
                          widget.imagePath,
                          height: 320,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                ),
              ),
            ),
            const SizedBox(height: 28),

            Card(
              elevation: 16,
              shadowColor: isUnknown
                  ? Colors.orange.withOpacity(0.3)
                  : Colors.teal.withOpacity(0.25),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isUnknown
                        ? [Colors.orange.shade50, Colors.white]
                        : [Colors.teal.shade50, Colors.white],
                  ),
                ),
                child: Column(
                  children: [
                    // Icon
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isUnknown
                            ? Colors.orange.shade100
                            : Colors.teal.shade100,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isUnknown
                              ? Colors.orange.shade600
                              : Colors.teal.shade300,
                          width: 5,
                        ),
                      ),
                      child: Icon(
                        isUnknown ? Icons.warning_amber_rounded : Icons.eco,
                        size: 72,
                        color: isUnknown ? Colors.orange.shade700 : Colors.teal,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Species Name
                    Text(
                      widget.speciesName,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: isUnknown
                            ? Colors.orange.shade800
                            : const Color(0xFF064e3b),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.commonName,
                      style: TextStyle(
                        fontSize: 17,
                        color: Colors.grey.shade700,
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),

                    // Edibility Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: widget.edibility.contains('EDIBLE')
                            ? Colors.green.shade100
                            : isUnknown
                            ? Colors.orange.shade100
                            : Colors.red.shade100,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: widget.edibility.contains('EDIBLE')
                              ? Colors.green.shade600
                              : isUnknown
                              ? Colors.orange.shade600
                              : Colors.red.shade600,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        widget.edibility,
                        style: TextStyle(
                          color: widget.edibility.contains('EDIBLE')
                              ? Colors.green.shade800
                              : isUnknown
                              ? Colors.orange.shade800
                              : Colors.red.shade800,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Full description (with confidence % when unknown)
                    Text(
                      widget.description,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.7,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    // ONLY SHOW CONFIDENCE SECTION WHEN CONFIDENCE ≥ 80%
                    if (!isUnknown) ...[
                      const SizedBox(height: 32),
                      const Divider(color: Colors.teal, thickness: 1.5),
                      const SizedBox(height: 16),
                      const Text(
                        'AI Confidence Level',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF064e3b),
                        ),
                      ),
                      const SizedBox(height: 16),
                      LinearProgressIndicator(
                        value: widget.confidence,
                        backgroundColor: Colors.grey.shade300,
                        valueColor: AlwaysStoppedAnimation(
                          Colors.teal.shade600,
                        ),
                        minHeight: 16,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${(widget.confidence * 100).toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.confidence > 0.9
                            ? 'Excellent match!'
                            : 'Good confidence',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}
