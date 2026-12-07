import 'package:sqflite/sqflite.dart';
import 'package:health_app/db_helper.dart';
import 'package:health_app/health_profile.dart';

class HealthProfileRepository {
  static Future<int> add(HealthProfile obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('healthProfile', obj.toMap());
  }

  // Chỉ sửa tên, quan hệ, năm sinh.
  static Future<int> update(HealthProfile obj) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'healthProfile',
      {
        'name': obj.name,
        'relationship': obj.relationship,
        'birthYear': obj.birthYear,
      },
      where: 'id = ?',
      whereArgs: [obj.id],
    );
  }

  // Xóa toàn bộ dữ liệu con của một hồ sơ (không xóa chính hồ sơ).
  static Future<void> deleteProfileData(
    DatabaseExecutor db,
    String profileId,
  ) async {
    await db.rawDelete(
      "DELETE FROM workoutSessionDetail WHERE sessionId IN (SELECT id FROM workoutSession WHERE profileId = ?)",
      [profileId],
    );
    for (String table in ['workoutSession', 'bodyMetric', 'goal', 'plan']) {
      await db.delete(table, where: 'profileId = ?', whereArgs: [profileId]);
    }
  }

  // Xóa hồ sơ kèm toàn bộ dữ liệu của hồ sơ đó.
  // Chặn xóa hồ sơ cuối cùng của tài khoản: trả về -1.
  static Future<int> delete(String id) async {
    Database db = await DbHelper.instance.database;
    var rows = await db.query(
      'healthProfile',
      columns: ['memberId'],
      where: 'id = ?',
      whereArgs: [id],
    );
    if (rows.isEmpty) return 0;
    String memberId = rows.first['memberId'] as String;
    if (await countByMember(memberId) <= 1) return -1;
    return await db.transaction((txn) async {
      await deleteProfileData(txn, id);
      return await txn.delete(
        'healthProfile',
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  static Future<int> countByMember(String memberId) async {
    Database db = await DbHelper.instance.database;
    var data = await db.rawQuery(
      "SELECT COUNT(*) AS total FROM healthProfile WHERE memberId = ?",
      [memberId],
    );
    return data.first['total'] as int;
  }

  // Hồ sơ cũ nhất (tạo lúc đăng ký) đứng đầu.
  static Future<List<HealthProfile>> getByMember(String memberId) async {
    Database db = await DbHelper.instance.database;
    var data = await db.query(
      'healthProfile',
      where: 'memberId = ?',
      whereArgs: [memberId],
      orderBy: 'rowid',
    );
    return data.map(HealthProfile.fromMap).toList();
  }

  static Future<HealthProfile?> getFirstByMember(String memberId) async {
    var list = await getByMember(memberId);
    return list.isEmpty ? null : list.first;
  }

  static Future<HealthProfile?> getHealthProfile(String id) async {
    Database db = await DbHelper.instance.database;
    var data = await db.query(
      'healthProfile',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (data.isNotEmpty) {
      return HealthProfile.fromMap(data.first);
    }
    return null;
  }

  // Tổng quan cho admin: kèm tên & email chủ tài khoản và đầy đủ chỉ số mới nhất.
  static Future<List<HealthProfile>> getOverview() async {
    Database db = await DbHelper.instance.database;
    String sql = """
      SELECT healthProfile.*,
        member.email AS ownerEmail,
        (member.surname || ' ' || member.givenName) AS ownerName,
        (SELECT weight FROM bodyMetric WHERE bodyMetric.profileId = healthProfile.id
           ORDER BY date DESC, time DESC, id DESC LIMIT 1) AS weight,
        (SELECT height FROM bodyMetric WHERE bodyMetric.profileId = healthProfile.id
           ORDER BY date DESC, time DESC, id DESC LIMIT 1) AS height,
        (SELECT heartRate FROM bodyMetric WHERE bodyMetric.profileId = healthProfile.id
           ORDER BY date DESC, time DESC, id DESC LIMIT 1) AS heartRate,
        (SELECT systolic FROM bodyMetric WHERE bodyMetric.profileId = healthProfile.id
           ORDER BY date DESC, time DESC, id DESC LIMIT 1) AS systolic,
        (SELECT diastolic FROM bodyMetric WHERE bodyMetric.profileId = healthProfile.id
           ORDER BY date DESC, time DESC, id DESC LIMIT 1) AS diastolic,
        (SELECT note FROM bodyMetric WHERE bodyMetric.profileId = healthProfile.id
           ORDER BY date DESC, time DESC, id DESC LIMIT 1) AS note
      FROM healthProfile JOIN member ON healthProfile.memberId = member.id
      ORDER BY member.email, healthProfile.rowid
    """;
    var data = await db.rawQuery(sql);
    return data.map(HealthProfile.fromMap).toList();
  }
}
