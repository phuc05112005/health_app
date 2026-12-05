import 'package:flutter/material.dart';
import 'package:health_app/activity_log.dart';
import 'package:health_app/activity_log_repository.dart';
import 'package:health_app/health_calc.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';

/// Nhật ký tập luyện (lịch sử). Nhật ký được ghi từ "Kế hoạch hôm nay"
/// hoặc khi bấm "Hoàn thành" ở lịch tập; ở đây chỉ xem và xóa.
class ActivityPage extends StatefulWidget {
  final String _title;
  const ActivityPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  String? _profileName;
  List<ActivityLog> _items = [];

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  void _loadLogs() async {
    if (!await SessionHelper.requireLogin(context)) return;
    String? id = await SessionHelper.profileId;
    String? name = await SessionHelper.profileName;
    var data = await ActivityLogRepository.getByProfile(id!);
    if (!mounted) return;
    setState(() {
      _profileName = name;
      _items = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _profileName == null
              ? widget._title
              : '${widget._title} (${_profileName})',
        ),
      ),
      body: _items.isEmpty
          ? const Center(
              child: Text(
                'Chưa có buổi tập nào.\nHãy ghi nhật ký từ Kế hoạch hôm nay hoặc hoàn thành một buổi trong Lịch tập.',
                textAlign: TextAlign.center,
              ),
            )
          : ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                ActivityLog item = _items[index];
                double calo = HealthCalc.calories(
                  item.minutes,
                  item.caloPerMinute ?? 0,
                );
                return ListTile(
                  title: Text('${item.activityName}: ${item.minutes} phút'),
                  subtitle: Text(
                    '${Helper.dayLabel(item.date)} (${item.date}) • ${calo.toStringAsFixed(0)} calo',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _onDelete(item.id!),
                  ),
                );
              },
            ),
    );
  }

  void _onDelete(int id) async {
    int ret = await ActivityLogRepository.delete(id);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã xóa');
      _loadLogs();
    } else {
      showMessage(context, 'Xóa thất bại');
    }
  }
}
