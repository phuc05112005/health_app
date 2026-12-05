/// Nhóm bài tập (Cardio, Sức mạnh, Linh hoạt).
class Category {
  final int id;
  final String name;
  Category({required this.id, required this.name});
  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(id: map['id'], name: map['name']);
  }
}
