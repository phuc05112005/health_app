class HealthProfile {
  final String id;
  final String memberId;
  final String? ownerEmail;
  final String? ownerName;
  final String name;
  final String relationship;
  final int birthYear;
  final double? weight;
  final double? height;
  final int? heartRate;
  final int? systolic;
  final int? diastolic;
  final String? note;

  HealthProfile({
    required this.id,
    required this.memberId,
    this.ownerEmail,
    this.ownerName,
    required this.name,
    required this.relationship,
    required this.birthYear,
    this.weight,
    this.height,
    this.heartRate,
    this.systolic,
    this.diastolic,
    this.note,
  });

  int get age => DateTime.now().year - birthYear;

  factory HealthProfile.fromMap(Map<String, dynamic> map) {
    return HealthProfile(
      id: map['id'],
      memberId: map['memberId'],
      ownerEmail: map.containsKey('ownerEmail') ? map['ownerEmail'] : null,
      ownerName: map.containsKey('ownerName') ? map['ownerName'] : null,
      name: map['name'],
      relationship: map['relationship'],
      birthYear: map['birthYear'],
      weight: map['weight'] == null ? null : (map['weight'] as num).toDouble(),
      height: map['height'] == null ? null : (map['height'] as num).toDouble(),
      heartRate: (map['heartRate'] as num?)?.toInt(),
      systolic: (map['systolic'] as num?)?.toInt(),
      diastolic: (map['diastolic'] as num?)?.toInt(),
      note: map.containsKey('note') ? map['note'] : null,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'memberId': memberId,
      'name': name,
      'relationship': relationship,
      'birthYear': birthYear,
    };
  }
}
