import 'package:flutter/material.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';
import 'package:health_app/workout_session.dart';
import 'package:health_app/workout_session_detail.dart';
import 'package:health_app/workout_session_detail_repository.dart';
import 'package:health_app/workout_session_repository.dart';

class SessionDetailsPage extends StatefulWidget {
  final String _title;
  const SessionDetailsPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _SessionDetailsPageState();
}

class _SessionDetailsPageState extends State<SessionDetailsPage> {
  WorkoutSession? _session;
  List<WorkoutSessionDetail> _details = [];
  bool _loaded = false;

  void _loadData(int id) async {
    if (!await SessionHelper.requireLogin(context)) return;
    var session = await WorkoutSessionRepository.getSession(id);
    var details = await WorkoutSessionDetailRepository.getBySession(id);
    if (!mounted) return;
    setState(() {
      _session = session;
      _details = details;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    int id = ModalRoute.of(context)!.settings.arguments as int;
    _loadData(id);
  }

  @override
  Widget build(BuildContext context) {
    if (_session == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget._title)),
        body: const Center(child: Text('Đang tải...')),
      );
    }
    WorkoutSession item = _session!;
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${Helper.displayDate(item.date)} • ${item.time}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Chip(
                  label: Text(item.statusName ?? ''),
                  backgroundColor: Helper.statusColor(item.statusId)
                      .withValues(alpha: 0.2),
                ),
                if (item.isOverdue)
                  const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Text(
                      'Quá hạn',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            Text('Hồ sơ: ${item.profileName ?? ''}'),
            if (item.memberEmail != null)
              Text('Tài khoản: ${item.memberEmail}'),
            Text('Tổng thời gian: ${item.totalMinutes} phút'),
            Text('Tổng calo: ${item.totalCalories.toStringAsFixed(0)}'),
            if (item.note != null) Text('Ghi chú: ${item.note}'),
            const SizedBox(height: 16),
            Text('Các bài tập', style: Theme.of(context).textTheme.titleMedium),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Bài tập')),
                  DataColumn(label: Text('Số phút')),
                  DataColumn(label: Text('Calo/phút')),
                  DataColumn(label: Text('Calo')),
                ],
                rows: _details.map((d) {
                  return DataRow(
                    cells: [
                      DataCell(Text(d.activityName ?? '')),
                      DataCell(Text('${d.minutes}')),
                      DataCell(Text(Helper.number(d.caloPerMinute ?? 0))),
                      DataCell(Text(d.calories.toStringAsFixed(0))),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
