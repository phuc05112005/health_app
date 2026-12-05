import 'package:health_app/activity_log_repository.dart';
import 'package:health_app/body_metric.dart';
import 'package:health_app/body_metric_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/schedule.dart';
import 'package:health_app/schedule_repository.dart';

/// Tạo danh sách nhắc nhở hiển thị ở trang chủ mỗi khi mở app hoặc quay về.
/// (Không dùng thông báo hệ thống vì cần thêm package ngoài chương trình học.)
class ReminderHelper {
  static Future<List<String>> getReminders(String profileId) async {
    List<String> list = [];
    String today = Helper.today();
    String now = Helper.nowTime();

    // 1. Lịch tập hôm nay và các buổi quá hạn
    List<Schedule> pending = await ScheduleRepository.getPending(
      profileId,
      today,
    );
    int overdue = 0;
    for (Schedule item in pending) {
      if (item.date == today) {
        if (item.time.compareTo(now) <= 0) {
          list.add(
            'Đã đến giờ tập ${item.activityName} (${item.time}, ${item.minutes} phút)',
          );
        } else {
          list.add('Sắp tới: ${item.activityName} lúc ${item.time}');
        }
      } else {
        overdue++;
      }
    }
    if (overdue > 0) {
      list.add('Bạn có $overdue buổi tập quá hạn chưa xác nhận');
    }

    // 2. Buổi chiều mà chưa vận động
    int logs = await ActivityLogRepository.countByDate(profileId, today);
    if (logs == 0 && now.compareTo('15:00') >= 0) {
      list.add('Hôm nay chưa ghi nhận buổi tập nào');
    }

    // 3. Cập nhật cân nặng
    BodyMetric? latest = await BodyMetricRepository.getLatest(profileId);
    if (latest == null) {
      list.add('Chưa có chỉ số cơ thể. Hãy nhập cân nặng và chiều cao đầu tiên');
    } else {
      int days = DateTime.now().difference(DateTime.parse(latest.date)).inDays;
      if (days >= 7) {
        list.add('Đã $days ngày chưa cập nhật cân nặng');
      }
    }
    return list;
  }
}
