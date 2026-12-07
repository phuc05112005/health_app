/// Nhóm bài tập (Cardio, Sức mạnh, Linh hoạt...). id null khi chưa lưu.
class Category {
  final int? id;
  final String name;
  Category({this.id, required this.name});
  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(id: map['id'], name: map['name']);
  }
  Map<String, Object?> toMap() {
    return {if (id != null) 'id': id, 'name': name};
  }
}
