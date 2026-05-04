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
      
      // Resize to model input size (416x416 for YOLOv8)
      decodedImage = img.copyResize(decodedImage, width: 416, height: 416);
      print("✓ Image resized to 416x416");
      
      // Convert image to input tensor (float32, normalized 0-1)
      List<List<List<List<double>>>> input = _imageToByteListFloat32(decodedImage);
      
      // Get output tensor info from interpreter
      var outputTensor = _interpreter.getOutputTensors()[0];
      List<int> outputShape = outputTensor.shape;
      print("✓ Output tensor shape: $outputShape");
      
      // Create output buffer with correct shape for YOLOv8 detection output
      List output;
      if (outputShape.length == 3 && outputShape[1] > 0) {
        // YOLOv8 detection format: [1, num_detections, attributes]
        // attributes = [x, y, w, h, objectness, class1, class2, ..., classN]
        output = List.filled(outputShape[0], 
          List.filled(outputShape[1], 
            List.filled(outputShape[2], 0.0)));
      } else if (outputShape.length == 2) {
        // Classification format: [1, num_classes]
        output = List.filled(outputShape[0], 
          List.filled(outputShape[1], 0.0));
      } else {
        // Fallback for other formats
        output = List.filled(1, List.filled(_labels!.length, 0.0));
      }
      
      // Run inference
      _interpreter.run(input, output);
      
      // Process output based on shape
      List<Map<String, dynamic>> predictions = [];
      
      if (outputShape.length == 3 && outputShape[2] > _labels!.length + 4) {
        // YOLOv8 detection output format
        print("Processing YOLOv8 detection output...");
        
        // Extract class scores from detection output
        // Classes start at index 5 (after x, y, w, h, objectness)
        for (int detIdx = 0; detIdx < outputShape[1]; detIdx++) {
          List<double> detectionOutput = (output[0][detIdx] as List).cast<double>();
          
          // Get objectness score (index 4)
          double objectness = detectionOutput.length > 4 ? detectionOutput[4] : 0.0;
          
          // Extract and process class scores
          for (int classIdx = 0; classIdx < _labels!.length; classIdx++) {
            int scoreIdx = 5 + classIdx;
            if (scoreIdx < detectionOutput.length) {
              double classScore = detectionOutput[scoreIdx];
              // Combine objectness and class score
              double confidence = (objectness * classScore).clamp(0.0, 1.0);
              
              predictions.add({
                'label': _labels![classIdx],
                'confidence': confidence,
                'detection_index': detIdx,
              });
            }
          }
        }
      } else {
        // Classification output format
        print("Processing classification output...");
        List<double> classificationOutput = (output[0] as List).cast<double>();
        
        for (int i = 0; i < _labels!.length && i < classificationOutput.length; i++) {
          predictions.add({
            'label': _labels![i],
            'confidence': classificationOutput[i],
          });
        }
      }
      
      // Sort by confidence descending
      predictions.sort((a, b) => (b['confidence'] as double).compareTo(a['confidence'] as double));
      
      // Apply softmax if needed (check if max confidence is > 1)
      if (predictions.isNotEmpty && (predictions.first['confidence'] as double) > 1.0) {
        print("Applying softmax normalization...");
        predictions = _applySoftmax(predictions);
      }
      
      if (predictions.isEmpty) {
        print("No valid predictions");
        return null;
      }
      
      final topPrediction = predictions.first;
      print("✓ Prediction: ${topPrediction['label']} (confidence: ${((topPrediction['confidence'] as double) * 100).toStringAsFixed(1)}%)");
      
      return [
        {
          'label': topPrediction['label'],
          'confidence': topPrediction['confidence'],
          'allPredictions': predictions.take(5).toList(),
        }
      ];
      
    } catch (e) {
      print("✗ Classification error: $e");
      print("Stack trace: $e");
      return null;
    }
  }
  
  /// Apply softmax to normalize predictions to probability distribution
  List<Map<String, dynamic>> _applySoftmax(List<Map<String, dynamic>> predictions) {
    // Get max value for numerical stability
    double maxVal = 0;
    for (var pred in predictions) {
      double val = pred['confidence'] as double;
      if (val > maxVal) maxVal = val;
    }
    
    // Calculate exp values
    double sumExp = 0;
    List<double> expValues = [];
    for (var pred in predictions) {
      double val = pred['confidence'] as double;
      double expVal = exp(val - maxVal);
      expValues.add(expVal);
      sumExp += expVal;
    }
    
    // Normalize to get probabilities
    for (int i = 0; i < predictions.length; i++) {
      predictions[i]['confidence'] = expValues[i] / sumExp;
    }
    
    return predictions;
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


