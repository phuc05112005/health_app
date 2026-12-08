import 'package:flutter/material.dart';
import 'package:health_app/body_metric.dart';
import 'package:health_app/body_metric_repository.dart';
import 'package:health_app/daily_stat.dart';
import 'package:health_app/goal.dart';
import 'package:health_app/goal_repository.dart';
import 'package:health_app/health_calc.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';
import 'package:health_app/workout_session_repository.dart';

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
    var stats = await WorkoutSessionRepository.getDailyStats(
      id,
      Helper.daysAgo(6),
      Helper.today(),
    );
    if (!mounted) return;
    setState(() {
      _profileName = name;
      _latest = latest;
      _goal = goal;
      _stats = stats;
    });
  }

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
    // double? progress;
    // if (_goal != null && _latest != null) {
    //   progress = HealthCalc.goalProgress(
    //     _goal!.startWeight,
    //     _goal!.targetWeight,
    //     _latest!.weight,
    //   );
    //   goalText = progress >= 1.0
    //       ? 'Đã đạt mục tiêu!'
    //       : 'Đã đạt ${(progress * 100).toStringAsFixed(0)}%';
    // }

    // 7 ngày từ cũ đến mới, ngày không tập thì ghi 0
    List<TableRow> tableRows = [
      TableRow(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
        children: [
          _headerCell('Ngày', Alignment.centerLeft),
          _headerCell('Số buổi', Alignment.center),
          _headerCell('Phút', Alignment.center),
          _headerCell('Calo', Alignment.centerRight),
        ],
      ),
    ];

    List<String> dates = [];
    List<int> minutesList = [];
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
      dates.add(date);
      minutesList.add(minutes);

      tableRows.add(
        TableRow(
          children: [
            _dataCell(Helper.dayLabel(date), Alignment.centerLeft),
            _dataCell('$sessions', Alignment.center),
            _dataCell('$minutes', Alignment.center),
            _dataCell(calories.toStringAsFixed(0), Alignment.centerRight),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _profileName == null
              ? widget._title
              : '${widget._title} ($_profileName)',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BMI mới nhất',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(bmiText),
                  ],
                ),
              ),
            ),
            // Card(
            //   child: Padding(
            //     padding: const EdgeInsets.all(12),
            //     child: Column(
            //       crossAxisAlignment: CrossAxisAlignment.start,
            //       children: [
            //         Text(
            //           'Mục tiêu cân nặng',
            //           style: Theme.of(context).textTheme.titleMedium,
            //         ),
            //         const SizedBox(height: 4),
            //         Text(goalText),
            //         if (progress != null) ...[
            //           const SizedBox(height: 6),
            //           LinearProgressIndicator(value: progress),
            //         ],
            //       ],
            //     ),
            //   ),
            // ),
            const SizedBox(height: 12),
            Text(
              '7 ngày gần nhất',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
                child: _buildChart(dates, minutesList),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Table(
                columnWidths: const {
                  0: FlexColumnWidth(2.2),
                  1: FlexColumnWidth(1.3),
                  2: FlexColumnWidth(1.2),
                  3: FlexColumnWidth(1.3),
                },
                border: TableBorder(
                  horizontalInside: BorderSide(
                    color: Theme.of(context).dividerColor,
                    width: 0.6,
                  ),
                ),
                children: tableRows,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tổng: $totalSessions buổi, $totalMinutes phút, ${totalCalories.toStringAsFixed(0)} calo',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerCell(String text, Alignment alignment) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Align(
        alignment: alignment,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _dataCell(String text, Alignment alignment) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Align(
        alignment: alignment,
        child: FittedBox(fit: BoxFit.scaleDown, child: Text(text)),
      ),
    );
  }

  // Biểu đồ cột đơn giản (tổng phút mỗi ngày), tự vẽ bằng widget có sẵn
  Widget _buildChart(List<String> dates, List<int> minutes) {
    int maxMinutes = 0;
    for (int m in minutes) {
      if (m > maxMinutes) maxMinutes = m;
    }
    const double maxBarHeight = 100;
    Color color = Theme.of(context).colorScheme.primary;
    return SizedBox(
      height: maxBarHeight + 54,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(dates.length, (i) {
          double barHeight = maxMinutes == 0
              ? 0
              : maxBarHeight * minutes[i] / maxMinutes;
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${minutes[i]}',
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  height: barHeight,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    Helper.shortDate(dates[i]),
                    style: const TextStyle(fontSize: 10),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
