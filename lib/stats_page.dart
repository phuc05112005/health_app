import 'package:flutter/material.dart';
import 'package:health_app/activity_log_repository.dart';
import 'package:health_app/body_metric.dart';
import 'package:health_app/body_metric_repository.dart';
import 'package:health_app/daily_stat.dart';
import 'package:health_app/goal.dart';
import 'package:health_app/goal_repository.dart';
import 'package:health_app/health_calc.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';

/// Trang thống kê: BMI, tiến độ mục tiêu và bảng 7 ngày gần nhất.
class StatsPage extends StatefulWidget {
  final String _title;
  const StatsPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  String? _profileName;
  BodyMetric? _latest;
  Goal? _goal;
  List<DailyStat> _stats = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    if (!await SessionHelper.requireLogin(context)) return;
    String? id = await SessionHelper.profileId;
    String? name = await SessionHelper.profileName;
    var latest = await BodyMetricRepository.getLatest(id!);
    var goal = await GoalRepository.getLatest(id);
    var stats = await ActivityLogRepository.getDailyStats(
      id,
      Helper.daysAgo(6),
    );
    if (!mounted) return;
    setState(() {
      _profileName = name;
      _latest = latest;
      _goal = goal;
      _stats = stats;
    });
  }

  // Tìm thống kê của một ngày, ngày không có dữ liệu thì trả null
  DailyStat? _findStat(String date) {
    for (DailyStat item in _stats) {
      if (item.date == date) return item;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    String bmiText = 'Chưa có dữ liệu';
    if (_latest != null) {
      double bmi = HealthCalc.bmi(_latest!.weight, _latest!.height);
      bmiText = '${bmi.toStringAsFixed(1)} (${HealthCalc.bmiLabel(bmi)})';
    }
    String goalText = 'Chưa có dữ liệu';
    double? progress;
    if (_goal != null && _latest != null) {
      progress = HealthCalc.goalProgress(
        _goal!.startWeight,
        _goal!.targetWeight,
        _latest!.weight,
      );
      goalText = 'Đã đạt ${(progress * 100).toStringAsFixed(0)}%';
    }

    // 7 ngày từ cũ đến mới, ngày không tập thì ghi 0
    List<DataRow> rows = [];
    int totalSessions = 0;
    int totalMinutes = 0;
    double totalCalories = 0;
    for (int i = 6; i >= 0; i--) {
      String date = Helper.daysAgo(i);
      DailyStat? stat = _findStat(date);
      int sessions = stat == null ? 0 : stat.sessions;
      int minutes = stat == null ? 0 : stat.minutes;
      double calories = stat == null ? 0 : stat.calories;
      totalSessions += sessions;
      totalMinutes += minutes;
      totalCalories += calories;
      rows.add(
        DataRow(
          cells: [
            DataCell(Text(Helper.dayLabel(date))),
            DataCell(Text('$sessions')),
            DataCell(Text('$minutes')),
            DataCell(Text(calories.toStringAsFixed(0))),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _profileName == null
              ? widget._title
              : '${widget._title} (${_profileName})',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('BMI mới nhất', style: Theme.of(context).textTheme.titleMedium),
            Text(bmiText),
            const SizedBox(height: 16),
            Text('Mục tiêu cân nặng', style: Theme.of(context).textTheme.titleMedium),
            Text(goalText),
            if (progress != null) LinearProgressIndicator(value: progress),
            const SizedBox(height: 16),
            Text('7 ngày gần nhất', style: Theme.of(context).textTheme.titleMedium),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Ngày')),
                  DataColumn(label: Text('Số buổi')),
                  DataColumn(label: Text('Phút')),
                  DataColumn(label: Text('Calo')),
                ],
                rows: rows,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tổng: $totalSessions buổi, $totalMinutes phút, ${totalCalories.toStringAsFixed(0)} calo',
            ),
          ],
        ),
      ),
    );
  }
}
