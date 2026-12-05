/// Hồ sơ sức khỏe của một người (bản thân hoặc người thân) thuộc một tài khoản.
/// ownerEmail, weight, height chỉ có khi lấy bằng getOverview (JOIN + truy vấn con).
class HealthProfile {
  final String id;
  final String memberId;
  final String? ownerEmail;
  final String name;
  final String relationship;
  final int birthYear;
  final double? weight;
  final double? height;
  HealthProfile({
    required this.id,
    required this.memberId,
    this.ownerEmail,
    required this.name,
    required this.relationship,
    required this.birthYear,
    this.weight,
    this.height,
  });

  int get age => DateTime.now().year - birthYear;

  factory HealthProfile.fromMap(Map<String, dynamic> map) {
    return HealthProfile(
      id: map['id'],
      memberId: map['memberId'],
      ownerEmail: map.containsKey('ownerEmail') ? map['ownerEmail'] : null,
      name: map['name'],
      relationship: map['relationship'],
      birthYear: map['birthYear'],
      weight: map['weight'] == null ? null : (map['weight'] as num).toDouble(),
      height: map['height'] == null ? null : (map['height'] as num).toDouble(),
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
