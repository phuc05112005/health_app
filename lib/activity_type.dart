import 'dart:io';

class ActivityType {
  final int? id;
  final int categoryId;
  final String? categoryName;
  final String name;
  final double caloPerMinute;
  final String intensity;
  final String description;
  final String? image;
  final String? equipment;
  final String? benefit;
  final String? note;

  ActivityType({
    this.id,
    required this.categoryId,
    this.categoryName,
    required this.name,
    required this.caloPerMinute,
    required this.intensity,
    required this.description,
    this.image,
    this.equipment,
    this.benefit,
    this.note,
  });

  bool get hasValidImage =>
      image != null && image!.isNotEmpty && File(image!).existsSync();

  factory ActivityType.fromMap(Map<String, dynamic> map) {
    return ActivityType(
      id: map['id'],
      categoryId: map['categoryId'],
      categoryName: map.containsKey('categoryName')
          ? map['categoryName']
          : null,
      name: map['name'],
      caloPerMinute: (map['caloPerMinute'] as num).toDouble(),
      intensity: map['intensity'],
      description: map['description'],
      image: map['image'],
      equipment: map['equipment'],
      benefit: map['benefit'],
      note: map['note'],
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'categoryId': categoryId,
      'name': name,
      'caloPerMinute': caloPerMinute,
      'intensity': intensity,
      'description': description,
      'image': image,
      'equipment': equipment,
      'benefit': benefit,
      'note': note,
    };
  }
}
