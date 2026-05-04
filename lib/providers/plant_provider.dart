import 'package:flutter/material.dart';
import '../models/plant_favorite.dart';
import '../services/database_service.dart';
import '../services/classifier_service.dart';
import '../services/plant_api_service.dart';

class PlantProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  final ClassifierService _classifierService = ClassifierService();
  final PlantApiService _apiService = PlantApiService();
  
  List<PlantFavorite> _favorites = [];
  List<PlantFavorite> get favorites => _favorites;

  List? _currentResult;
  List? get currentResult => _currentResult;
  
  Map<String, dynamic>? _plantApiData;
  Map<String, dynamic>? get plantApiData => _plantApiData;

  bool _isAnalyzing = false;
  bool get isAnalyzing => _isAnalyzing;
  
  bool _modelLoaded = false;
  bool get modelLoaded => _modelLoaded;

  PlantProvider() {
    loadFavorites();
    _initializeModel();
  }

  Future<void> _initializeModel() async {
    try {
      await _classifierService.loadModel();
      _modelLoaded = _classifierService.isLoaded;
    } catch (e) {
      print("Error initializing model: $e");
      _modelLoaded = false;
    }
    notifyListeners();
  }

  Future<void> loadFavorites() async {
    _favorites = await _dbService.getFavorites();
    notifyListeners();
  }

  Future<void> analyzeImage(String path) async {
    _isAnalyzing = true;
    _plantApiData = null;
    notifyListeners();

    try {
      _currentResult = await _classifierService.classifyImage(path);
      
      // Fetch API data if we have a result
      if (_currentResult != null && _currentResult!.isNotEmpty) {
        final label = _currentResult![0]['label'];
        _plantApiData = await _apiService.searchPlant(label);
        if (_plantApiData != null) {
          print('Plant API Data fetched: $_plantApiData');
        }
      }
    } catch (e) {
      print("Analysis error: $e");
      _currentResult = null;
      _plantApiData = null;
    } finally {
      _isAnalyzing = false;
      notifyListeners();
    }
  }

  Future<void> saveToFavorites(String label, double confidence, String? imagePath) async {
    final favorite = PlantFavorite(
      label: label,
      confidence: confidence,
      date: DateTime.now().toIso8601String(),
      imagePath: imagePath,
    );
    await _dbService.insertFavorite(favorite);
    await loadFavorites();
  }

  Future<void> removeFavorite(int id) async {
    await _dbService.deleteFavorite(id);
    await loadFavorites();
  }

  @override
  void dispose() {
    _classifierService.dispose();
    super.dispose();
  }
}
