/// Vai trò của tài khoản (member, admin).
class Role {
  final int id;
  final String name;

  Role({required this.id, required this.name});
  factory Role.fromMap(Map<String, dynamic> map) {
    return Role(id: map['id'], name: map['name']);
  }
  Map<String, Object?> toMap() {
    return {'id': id, 'name': name};
  }
}
