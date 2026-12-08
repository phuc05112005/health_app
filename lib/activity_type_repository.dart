import 'package:sqflite/sqflite.dart';
import 'package:health_app/activity_type.dart';
import 'package:health_app/db_helper.dart';
import 'package:health_app/helper.dart';

class ActivityTypeRepository {
  static Future<int> add(ActivityType obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('activityType', obj.toMap());
  }

  static Future<int> update(ActivityType obj) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'activityType',
      obj.toMap(),
      where: 'id = ?',
      whereArgs: [obj.id],
    );
  }

  static Future<int> delete(int id) async {
    Database db = await DbHelper.instance.database;
    return await db.delete('activityType', where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> countUsage(int id) async {
    Database db = await DbHelper.instance.database;
    int total = 0;
    for (String table in ['plan', 'workoutSessionDetail']) {
      var data = await db.rawQuery(
        "SELECT COUNT(*) AS total FROM $table WHERE activityTypeId = ?",
        [id],
      );
      total += data.first['total'] as int;
    }
    return total;
  }

  static Future<int> countFiltered({
    int? categoryId,
    String keyword = '',
  }) async {
    Database db = await DbHelper.instance.database;
    List<Object?> args = [];
    List<String> conditions = [];
    String kw = keyword.trim();
    if (kw.isNotEmpty) {
      List<String> patterns = Helper.likePatterns(kw);
      conditions.add(
        '(${patterns.map((_) => 'activityType.name LIKE ?').join(' OR ')})',
      );
      args.addAll(patterns);
    }
    if (categoryId != null) {
      conditions.add('activityType.categoryId = ?');
      args.add(categoryId);
    }
    String whereClause = conditions.isEmpty
        ? ''
        : 'WHERE ${conditions.join(' AND ')}';
    var data = await db.rawQuery(
      "SELECT COUNT(*) AS total FROM activityType $whereClause",
      args,
    );
    return data.first['total'] as int;
  }

  // Lấy danh sách bài tập mới nhất có phân trang (kết hợp lọc danh mục & tìm kiếm).
  static Future<List<ActivityType>> getPaged({
    int page = 1,
    int pageSize = 6,
    int? categoryId,
    String keyword = '',
  }) async {
    Database db = await DbHelper.instance.database;
    List<Object?> args = [];
    List<String> conditions = [];
    String kw = keyword.trim();
    if (kw.isNotEmpty) {
      List<String> patterns = Helper.likePatterns(kw);
      conditions.add(
        '(${patterns.map((_) => 'activityType.name LIKE ?').join(' OR ')})',
      );
      args.addAll(patterns);
    }
    if (categoryId != null) {
      conditions.add('activityType.categoryId = ?');
      args.add(categoryId);
    }
    String whereClause = conditions.isEmpty
        ? ''
        : 'WHERE ${conditions.join(' AND ')}';

    int offset = (page - 1) * pageSize;
    var data = await db.rawQuery(
      """
      SELECT activityType.*, category.name AS categoryName
      FROM activityType
      JOIN category ON activityType.categoryId = category.id
      $whereClause
      ORDER BY activityType.id DESC
      LIMIT ? OFFSET ?
      """,
      [...args, pageSize, offset],
    );
    return data.map(ActivityType.fromMap).toList();
  }

  static Future<List<ActivityType>> getActivityTypes() async {
    Database db = await DbHelper.instance.database;
    var data = await db.rawQuery("""
      SELECT activityType.*, category.name AS categoryName
      FROM activityType
      JOIN category ON activityType.categoryId = category.id
      ORDER BY activityType.id
    """);
    return data.map(ActivityType.fromMap).toList();
  }

  static Future<List<ActivityType>> getActivityTypesByCategory(
    int categoryId,
  ) async {
    Database db = await DbHelper.instance.database;
    var data = await db.rawQuery(
      """
      SELECT activityType.*, category.name AS categoryName
      FROM activityType
      JOIN category ON activityType.categoryId = category.id
      WHERE activityType.categoryId = ?
      ORDER BY activityType.id
      """,
      [categoryId],
    );
    return data.map(ActivityType.fromMap).toList();
  }

  // Tìm theo tên bài tập (LIKE '%từ khóa%'), có thể kết hợp lọc theo danh mục.
  static Future<List<ActivityType>> search(
    String keyword, {
    int? categoryId,
  }) async {
    Database db = await DbHelper.instance.database;
    List<String> patterns = Helper.likePatterns(keyword);
    List<Object?> args = [];
    List<String> conditions = [];
    conditions.add(
      '(${patterns.map((_) => 'activityType.name LIKE ?').join(' OR ')})',
    );
    args.addAll(patterns);
    if (categoryId != null) {
      conditions.add('activityType.categoryId = ?');
      args.add(categoryId);
    }
    var data = await db.rawQuery("""
      SELECT activityType.*, category.name AS categoryName
      FROM activityType
      JOIN category ON activityType.categoryId = category.id
      WHERE ${conditions.join(' AND ')}
      ORDER BY activityType.id
      """, args);
    return data.map(ActivityType.fromMap).toList();
  }

  static Future<ActivityType?> getActivityType(int id) async {
    Database db = await DbHelper.instance.database;
    var data = await db.rawQuery(
      """
      SELECT activityType.*, category.name AS categoryName
      FROM activityType
      JOIN category ON activityType.categoryId = category.id
      WHERE activityType.id = ?
      """,
      [id],
    );
    if (data.isNotEmpty) {
      return ActivityType.fromMap(data.first);
    }
    return null;
  }

  // Các bài tập cùng nhóm (trừ chính nó), dùng cho mục "Bài tập cùng nhóm".
  static Future<List<ActivityType>> getRelation(int id, int categoryId) async {
    Database db = await DbHelper.instance.database;
    var data = await db.rawQuery(
      """
      SELECT activityType.*, category.name AS categoryName
      FROM activityType
      JOIN category ON activityType.categoryId = category.id
      WHERE activityType.categoryId = ? AND activityType.id <> ?
      ORDER BY activityType.id
      """,
      [categoryId, id],
    );
    return data.map(ActivityType.fromMap).toList();
  }
}
