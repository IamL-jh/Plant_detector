import 'package:tflite_flutter/tflite_flutter.dart';
import 'dart:io';
import 'dart:math';
import 'package:image/image.dart' as img;
import 'package:flutter/services.dart';

class ClassifierService {
  static List<String>? _labels;
  late Interpreter _interpreter;
  
  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;

  /// Load the TFLite model and labels
  Future<void> loadModel() async {
    try {
      print("Loading TFLite model...");
      
      // Load interpreter from asset
      _interpreter = await Interpreter.fromAsset('assets/plant_disease_model.tflite');
      print("✓ Interpreter loaded");
      
      // Load labels from assets
      final labelData = await rootBundle.loadString('assets/labels.txt');
      _labels = labelData.split('\n').where((line) => line.trim().isNotEmpty).toList();
      print("✓ Labels loaded: ${_labels!.length} classes");
      
      _isLoaded = true;
      print("✓ Model ready for inference");
    } catch (e) {
      print("✗ Error loading model: $e");
      _isLoaded = false;
      rethrow;
    }
  }

  /// Classify an image from file path
  Future<List?> classifyImage(String imagePath) async {
    if (!_isLoaded || _labels == null) {
      print("Model not loaded. Attempting to load...");
      await loadModel();
    }
    
    if (!_isLoaded) {
      print("Failed to load model");
      return null;
    }
    
    try {
      // Check if file exists
      final File imageFile = File(imagePath);
      if (!imageFile.existsSync()) {
        print("Image file not found: $imagePath");
        return null;
      }
      
      print("Running inference on: $imagePath");
      
      // Load and process image
      final imageBytes = imageFile.readAsBytesSync();
      img.Image? decodedImage = img.decodeImage(imageBytes);
      
      if (decodedImage == null) {
        print("Failed to decode image");
        return null;
      }
      
      print("✓ Image decoded: ${decodedImage.width}x${decodedImage.height}");
      
      // Resize to model input size (typically 416x416 for YOLOv8)
      decodedImage = img.copyResize(decodedImage, width: 416, height: 416);
      print("✓ Image resized to 416x416");
      
      // Convert image to input tensor (float32, normalized 0-1)
      List<List<List<List<double>>>> input = _imageToByteListFloat32(decodedImage);
      
      // Prepare output buffer - assuming 50 classes for plant diseases
      List<List<double>> output = List.filled(1, List.filled(_labels!.length, 0.0));
      
      // Run inference
      _interpreter.run(input, output);
      
      // Process output
      List<Map<String, dynamic>> predictions = [];
      
      for (int i = 0; i < _labels!.length; i++) {
        predictions.add({
          'label': _labels![i],
          'confidence': output[0][i],
        });
      }
      
      // Sort by confidence descending
      predictions.sort((a, b) => (b['confidence'] as double).compareTo(a['confidence'] as double));
      
      if (predictions.isEmpty) {
        print("No valid predictions");
        return null;
      }
      
      final topPrediction = predictions.first;
      print("Prediction: ${topPrediction['label']} (confidence: ${((topPrediction['confidence'] as double) * 100).toStringAsFixed(1)}%)");
      
      return [
        {
          'label': topPrediction['label'],
          'confidence': topPrediction['confidence'],
          'allPredictions': predictions.take(5).toList(),
        }
      ];
      
    } catch (e) {
      print("✗ Classification error: $e");
      return null;
    }
  }

  /// Convert image to 4D tensor for model input
  List<List<List<List<double>>>> _imageToByteListFloat32(img.Image image) {
    List<List<List<List<double>>>> convertedBytes = List.filled(
      1,
      List.filled(
        image.height,
        List.filled(image.width, List.filled(3, 0.0)),
      ),
    );

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        var pixel = image.getPixelSafe(x, y);
        convertedBytes[0][y][x][0] = pixel.r.toDouble() / 255.0;
        convertedBytes[0][y][x][1] = pixel.g.toDouble() / 255.0;
        convertedBytes[0][y][x][2] = pixel.b.toDouble() / 255.0;
      }
    }
    return convertedBytes;
  }

  void dispose() {
    _interpreter.close();
  }
}


