import 'package:flutter/material.dart';

class PlantInfoView extends StatelessWidget {
  final Map<String, dynamic> plantData;
  final String modelLabel;
  final double confidence;

  const PlantInfoView({
    super.key,
    required this.plantData,
    required this.modelLabel,
    required this.confidence,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plant Information'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Section with Plant Image
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green[700]!, Colors.green[500]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Plant Image if available
                  if (plantData['default_image'] != null && plantData['default_image']['medium_url'] != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          plantData['default_image']['medium_url'],
                          height: 250,
                          width: 250,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 250,
                              width: 250,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(Icons.image_not_supported, color: Colors.white, size: 48),
                            );
                          },
                        ),
                      ),
                    ),
                  
                  // Model Detection
                  Text(
                    'Detected as:',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    plantData['common_name'] ?? modelLabel.split(' ')[0],
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Confidence: ${confidence.toStringAsFixed(1)}%',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Main Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Common Name
                  if (plantData['common_name'] != null)
                    _buildInfoCard(
                      context,
                      'Common Name',
                      plantData['common_name'],
                      Icons.local_florist,
                      Colors.pink[600]!,
                    ),

                  // Scientific Name
                  if (plantData['scientific_name'] != null && (plantData['scientific_name'] as List).isNotEmpty)
                    _buildInfoCard(
                      context,
                      'Scientific Name',
                      (plantData['scientific_name'] as List).join(', '),
                      Icons.science,
                      Colors.purple[600]!,
                    ),

                  // Sunlight
                  if (plantData['sunlight'] != null)
                    _buildInfoCard(
                      context,
                      'Sunlight Requirements',
                      plantData['sunlight'] is List
                          ? (plantData['sunlight'] as List).join('\n')
                          : plantData['sunlight'].toString(),
                      Icons.wb_sunny,
                      Colors.orange[600]!,
                    ),

                  // Watering
                  if (plantData['watering'] != null)
                    _buildInfoCard(
                      context,
                      'Watering Schedule',
                      plantData['watering'].toString(),
                      Icons.opacity,
                      Colors.blue[600]!,
                    ),

                  // Growth Habit
                  if (plantData['growth_habit'] != null)
                    _buildInfoCard(
                      context,
                      'Growth Habit',
                      plantData['growth_habit'].toString(),
                      Icons.eco,
                      Colors.teal[600]!,
                    ),

                  // Mature Height
                  if (plantData['mature_height'] != null)
                    _buildInfoCard(
                      context,
                      'Mature Height',
                      '${plantData['mature_height']['min']} - ${plantData['mature_height']['max']} ${plantData['mature_height']['unit']}',
                      Icons.height,
                      Colors.indigo[600]!,
                    ),

                  // Toxicity
                  if (plantData['toxicity'] != null && plantData['toxicity'].toString().isNotEmpty)
                    _buildInfoCard(
                      context,
                      'Toxicity',
                      plantData['toxicity'].toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', ''),
                      Icons.warning_amber,
                      Colors.red[600]!,
                    ),

                  // Hardiness
                  if (plantData['hardiness'] != null && plantData['hardiness'].toString().isNotEmpty)
                    _buildInfoCard(
                      context,
                      'Hardiness Zones',
                      plantData['hardiness'].toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', ''),
                      Icons.thermostat,
                      Colors.cyan[600]!,
                    ),

                  // Edible
                  if (plantData['edible'] != null)
                    _buildInfoCard(
                      context,
                      'Edible',
                      plantData['edible'] == true ? 'Yes' : 'No',
                      Icons.restaurant,
                      Colors.green[600]!,
                    ),

                  // Medicinal
                  if (plantData['medicinal'] != null)
                    _buildInfoCard(
                      context,
                      'Medicinal Properties',
                      plantData['medicinal'] == true ? 'Yes' : 'No',
                      Icons.medical_services,
                      Colors.red[400]!,
                    ),

                  // Poisonous to Pets
                  if (plantData['poisonous_to_pets'] != null)
                    _buildInfoCard(
                      context,
                      'Poisonous to Pets',
                      plantData['poisonous_to_pets'] == true ? 'Yes - Be careful' : 'No - Safe',
                      Icons.pets,
                      plantData['poisonous_to_pets'] == true ? Colors.red[600]! : Colors.green[600]!,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context,
    String title,
    String content,
    IconData icon,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[700],
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
