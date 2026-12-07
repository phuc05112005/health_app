import 'package:health_app/body_metric.dart';
import 'package:health_app/body_metric_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/workout_session.dart';
import 'package:health_app/workout_session_repository.dart';

/// Tạo danh sách nhắc nhở hiển thị ở trang chủ cho hồ sơ đang chọn.
/// (Không dùng thông báo hệ thống vì cần thêm package ngoài.)
class ReminderHelper {
  static Future<List<String>> getReminders(String profileId) async {
    List<String> list = [];
    String today = Helper.today();
    String now = Helper.nowTime();

    // 1 và 2. Buổi "Chờ tập" hôm nay sắp đến giờ, và các buổi đã quá hạn
    List<WorkoutSession> pending = await WorkoutSessionRepository.getPending(
      profileId,
      today,
    );
    int overdue = 0;
    for (WorkoutSession item in pending) {
      if (item.isOverdue) {
        overdue++;
      } else {
        list.add(
          'Sắp đến giờ tập lúc ${item.time} (${item.totalMinutes} phút)',
        );
      }
    }
    if (overdue > 0) {
      list.add('Bạn có $overdue buổi tập quá hạn chưa xác nhận');
    }

    // 3. Sau 15:00 mà hôm nay chưa có buổi nào hoàn thành
    int done = await WorkoutSessionRepository.countByDateAndStatus(
      profileId,
      today,
      2,
    );
    if (done == 0 && now.compareTo('15:00') >= 0) {
      list.add('Hôm nay chưa có buổi tập nào hoàn thành');
    }

    // 4. Từ 7 ngày chưa cập nhật cân nặng
    BodyMetric? latest = await BodyMetricRepository.getLatest(profileId);
    if (latest == null) {
      list.add(
        'Chưa có chỉ số cơ thể. Hãy nhập cân nặng và chiều cao đầu tiên',
      );
    } else {
      int days = Helper.daysSince(latest.date);
      if (days >= 7) {
        list.add('Đã $days ngày chưa cập nhật cân nặng');
      }
    }
    return list;
  }
}
