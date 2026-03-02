// lib/services/seaweed_classifier.dart
import 'dart:io';
import 'dart:math';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img_lib;

class SeaweedClassifier {
  Interpreter? _interpreter;

  // MUST match the exact order of classes from training!
  final List<String> _labels = [
    'Caulerpa_lentillifera',
    'Kappaphycus_alvarezii',
    'Porphyra',
  ];

  Future<void> loadModel() async {
    _interpreter ??= await Interpreter.fromAsset(
      'assets/models/seaweed_model.tflite',
    );
  }

  Future<Map<String, dynamic>> classifyImage(File imageFile) async {
    await loadModel();

    final imageBytes = await imageFile.readAsBytes();
    final img_lib.Image? originalImage = img_lib.decodeImage(imageBytes);
    if (originalImage == null) {
      throw Exception("Failed to decode image");
    }

    // Resize to model input size
    final resizedImage = img_lib.copyResize(
      originalImage,
      width: 224,
      height: 224,
    );

    // Create input tensor: [1, 224, 224, 3]
    final input = List.generate(
      1,
      (_) => List.generate(224, (y) {
        return List.generate(224, (x) {
          final pixel = resizedImage.getPixel(x, y); // Returns Pixel object
          return [
            pixel.r.toDouble() / 255.0, // Red
            pixel.g.toDouble() / 255.0, // Green
            pixel.b.toDouble() / 255.0, // Blue
          ];
        });
      }),
    );

    // Output tensor: [1, 3]
    final output = List.generate(1, (_) => List.filled(3, 0.0));

    _interpreter!.run(input, output);

    final scores = output[0];
    final maxScore = scores.reduce(max);
    final index = scores.indexOf(maxScore);

    return {'speciesName': _labels[index], 'confidence': maxScore};
  }
}
