import 'package:flutter/material.dart';
import 'package:health_app/body_metric.dart';
import 'package:health_app/body_metric_repository.dart';
import 'package:health_app/goal.dart';
import 'package:health_app/goal_repository.dart';
import 'package:health_app/health_calc.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';

/// Mục tiêu cân nặng: xem tiến độ và đặt mục tiêu mới (trang /goal_add).
class GoalPage extends StatefulWidget {
  final String _title;
  const GoalPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _GoalPageState();
}

class _GoalPageState extends State<GoalPage> {
  String? _profileName;
  Goal? _goal;
  BodyMetric? _latest;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    if (!await SessionHelper.requireLogin(context)) return;
    String? id = await SessionHelper.profileId;
    String? name = await SessionHelper.profileName;
    var goal = await GoalRepository.getLatest(id!);
    var latest = await BodyMetricRepository.getLatest(id);
    if (!mounted) return;
    setState(() {
      _profileName = name;
      _goal = goal;
      _latest = latest;
    });
  }

  @override
  Widget build(BuildContext context) {
    double progress = 0;
    if (_goal != null && _latest != null) {
      progress = HealthCalc.goalProgress(
        _goal!.startWeight,
        _goal!.targetWeight,
        _latest!.weight,
      );
    }
    bool reached = _goal != null && _latest != null && progress >= 1.0;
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_goal == null)
              const Text('Chưa có mục tiêu')
            else ...[
              Text(
                'Mục tiêu cân nặng',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                'Lúc đặt mục tiêu: ${_goal!.startWeight.toStringAsFixed(1)} kg',
              ),
              Text('Mục tiêu: ${_goal!.targetWeight.toStringAsFixed(1)} kg'),
              Text(
                _latest == null
                    ? 'Hiện tại: chưa có dữ liệu'
                    : 'Hiện tại: ${_latest!.weight.toStringAsFixed(1)} kg',
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: progress),
              Text('Đã đạt ${(progress * 100).toStringAsFixed(0)}%'),
              if (reached)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Chip(
                    avatar: Icon(Icons.emoji_events, color: Colors.amber),
                    label: Text('Đã đạt mục tiêu!'),
                  ),
                ),
            ],
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _onSetGoal,
              icon: const Icon(Icons.flag),
              label: const Text('Đặt mục tiêu mới'),
            ),
          ],
        ),
      ),
    );
  }

  void _onSetGoal() async {
    // Bắt buộc có ít nhất 1 chỉ số cơ thể: cân nặng mới nhất làm cân nặng bắt đầu
    if (_latest == null) {
      showMessage(context, 'Hãy nhập chỉ số cơ thể trước');
      return;
    }
    var result = await Navigator.pushNamed(context, '/goal_add');
    if (result == true) {
      _loadData();
    }
  }
}
