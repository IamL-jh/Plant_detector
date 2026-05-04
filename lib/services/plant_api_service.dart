import 'package:http/http.dart' as http;
import 'dart:convert';

class PlantApiService {
  static const String baseUrl = 'https://perenual.com/api/species-list';
  static const String apiKey = 'sk-4tuF69f70f67c31af16947';

  Future<Map<String, dynamic>?> searchPlant(String plantName) async {
    try {
      // Clean plant name - extract just the plant type
      String cleanName = _extractPlantType(plantName);
      
      final response = await http.get(
        Uri.parse('$baseUrl?q=$cleanName&key=$apiKey'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['data'] != null && (data['data'] as List).isNotEmpty) {
          return data['data'][0];
        }
      }
      return null;
    } catch (e) {
      print('Error searching plant: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> getPlantDetails(int plantId) async {
    try {
      final response = await http.get(
        Uri.parse('https://perenual.com/api/species/details/$plantId?key=$apiKey'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error fetching plant details: $e');
      return null;
    }
  }

  String _extractPlantType(String label) {
    // Extract plant name from labels like "Rose with Black Spot", "Tomato Plant"
    final parts = label.toLowerCase().split(' ');
    if (parts.isNotEmpty) {
      return parts[0]; // Return the first word (plant type)
    }
    return label;
  }

  String? getCareInfo(Map<String, dynamic> plantData) {
    try {
      if (plantData['care_guides'] != null && 
          (plantData['care_guides'] as List).isNotEmpty) {
        return plantData['care_guides'][0]['section'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  String? getWateringInfo(Map<String, dynamic> plantData) {
    try {
      if (plantData['watering'] != null) {
        return plantData['watering'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  String? getDiseaseInfo(Map<String, dynamic> plantData) {
    try {
      if (plantData['common_diseases'] != null) {
        List diseases = plantData['common_diseases'];
        return diseases.isNotEmpty ? diseases.join(', ') : 'None reported';
      }
      return 'None reported';
    } catch (e) {
      return null;
    }
  }
}
