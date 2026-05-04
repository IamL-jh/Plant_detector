import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/plant_provider.dart';
import 'package:fl_chart/fl_chart.dart';

class HistoryView extends StatelessWidget {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detection History')),
      body: Consumer<PlantProvider>(
        builder: (context, provider, child) {
          if (provider.favorites.isEmpty) {
            return const Center(child: Text('No history yet.'));
          }

          return Column(
            children: [
              const SizedBox(height: 20),
              SizedBox(
                height: 200,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: PieChart(
                    PieChartData(
                      sections: _getSections(provider.favorites),
                      centerSpaceRadius: 40,
                      sectionsSpace: 2,
                    ),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Distribution of detections', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: provider.favorites.length,
                  itemBuilder: (context, index) {
                    final item = provider.favorites[index];
                    return Dismissible(
                      key: Key(item.id.toString()),
                      onDismissed: (direction) {
                        provider.removeFavorite(item.id!);
                      },
                      background: Container(color: Colors.red, child: const Icon(Icons.delete, color: Colors.white)),
                      child: ListTile(
                        leading: item.imagePath != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(File(item.imagePath!), width: 50, height: 50, fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported),
                                ),
                              )
                            : const Icon(Icons.eco),
                        title: Text(item.label),
                        subtitle: Text('${item.confidence.toStringAsFixed(1)}% - ${item.date.split('T')[0]}'),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<PieChartSectionData> _getSections(List favorites) {
    final Map<String, int> counts = {};
    for (var f in favorites) {
      counts[f.label] = (counts[f.label] ?? 0) + 1;
    }

    final colors = [Colors.green, Colors.blue, Colors.orange, Colors.red, Colors.purple, Colors.teal];
    int index = 0;

    return counts.entries.map((entry) {
      final color = colors[index % colors.length];
      index++;
      return PieChartSectionData(
        color: color,
        value: entry.value.toDouble(),
        title: '${entry.value}',
        radius: 50,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();
  }
}
