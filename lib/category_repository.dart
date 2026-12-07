import 'package:sqflite/sqflite.dart';
import 'package:health_app/category.dart';
import 'package:health_app/db_helper.dart';

class CategoryRepository {
  static Future<int> add(Category obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('category', obj.toMap());
  }

  static Future<int> update(Category obj) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'category',
      {'name': obj.name},
      where: 'id = ?',
      whereArgs: [obj.id],
    );
  }

  static Future<int> delete(int id) async {
    Database db = await DbHelper.instance.database;
    return await db.delete('category', where: 'id = ?', whereArgs: [id]);
  }

  // Số bài tập đang thuộc danh mục (có bài tập thì không cho xóa danh mục).
  static Future<int> countActivityTypes(int id) async {
    Database db = await DbHelper.instance.database;
    var data = await db.rawQuery(
      "SELECT COUNT(*) AS total FROM activityType WHERE categoryId = ?",
      [id],
    );
    return data.first['total'] as int;
  }

  static Future<List<Category>> getCategories() async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> data = await db.query('category', orderBy: 'id');
    return data.map(Category.fromMap).toList();
  }
}
