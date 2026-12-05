import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';
import 'package:health_app/db_helper.dart';
import 'package:health_app/role.dart';

class RoleRepository {
  static Future<List<Role>> getRoles() async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> data = await db.query('role');
    return data.map(Role.fromMap).toList();
  }

  static Future<Role?> getRoleByName(String name) async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> data = await db.query(
      'role',
      where: 'name = ?',
      whereArgs: [name],
    );
    if (data.isNotEmpty) {
      return Role.fromMap(data.first);
    }
    return null;
  }
}
