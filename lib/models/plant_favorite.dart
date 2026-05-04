class PlantFavorite {
  final int? id;
  final String label;
  final double confidence;
  final String date;
  final String? imagePath;

  PlantFavorite({
    this.id,
    required this.label,
    required this.confidence,
    required this.date,
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'label': label,
      'confidence': confidence,
      'date': date,
      'imagePath': imagePath,
    };
  }

  factory PlantFavorite.fromMap(Map<String, dynamic> map) {
    return PlantFavorite(
      id: map['id'],
      label: map['label'],
      confidence: map['confidence'],
      date: map['date'],
      imagePath: map['imagePath'],
    );
  }
}
