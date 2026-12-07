import 'package:sqflite/sqflite.dart';
import 'package:health_app/db_helper.dart';
import 'package:health_app/workout_session_detail.dart';

class WorkoutSessionDetailRepository {
  // Các bài tập trong một buổi tập, kèm tên và calo/phút.
  static Future<List<WorkoutSessionDetail>> getBySession(int sessionId) async {
    Database db = await DbHelper.instance.database;
    String sql = """
      SELECT workoutSessionDetail.*, activityType.name AS activityName,
             activityType.caloPerMinute AS caloPerMinute
      FROM workoutSessionDetail JOIN activityType
        ON workoutSessionDetail.activityTypeId = activityType.id
      WHERE workoutSessionDetail.sessionId = ?
      ORDER BY workoutSessionDetail.id
    """;
    var data = await db.rawQuery(sql, [sessionId]);
    return data.map(WorkoutSessionDetail.fromMap).toList();
  }
}
