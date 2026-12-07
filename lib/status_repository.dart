import 'package:sqflite/sqflite.dart';
import 'package:health_app/db_helper.dart';
import 'package:health_app/status.dart';

class StatusRepository {
  static Future<List<Status>> getStatuses() async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> data = await db.query('status', orderBy: 'id');
    return data.map(Status.fromMap).toList();
  }
}
