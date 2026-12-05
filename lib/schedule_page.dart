import 'package:flutter/material.dart';
import 'package:health_app/activity_log.dart';
import 'package:health_app/activity_log_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/schedule.dart';
import 'package:health_app/schedule_repository.dart';
import 'package:health_app/session_helper.dart';

/// Lịch tập: xem, hoàn thành, bỏ qua, xóa. Thêm lịch ở trang /schedule_add.
class SchedulePage extends StatefulWidget {
  final String _title;
  const SchedulePage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  String? _profileName;
  List<Schedule> _items = [];

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  void _loadSchedules() async {
    if (!await SessionHelper.requireLogin(context)) return;
    String? id = await SessionHelper.profileId;
    String? name = await SessionHelper.profileName;
    var data = await ScheduleRepository.getByProfile(id!);
    if (!mounted) return;
    setState(() {
      _profileName = name;
      _items = data;
    });
  }

  // Chờ tập mà đã qua ngày thì gọi là quá hạn
  bool _isOverdue(Schedule item) {
    return item.statusId == 1 && item.date.compareTo(Helper.today()) < 0;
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: ElevatedButton.icon(
              onPressed: _onAdd,
              label: const Text('Thêm lịch tập'),
              icon: const Icon(Icons.add),
            ),
          ),
          Expanded(
            child: _items.isEmpty
                ? const Center(child: Text('Chưa có lịch tập'))
                : ListView.builder(
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      Schedule item = _items[index];
                      String status = _isOverdue(item)
                          ? 'Quá hạn'
                          : (item.statusName ?? '');
                      bool pending = item.statusId == 1;
                      // Chỉ được xác nhận hoàn thành khi đã đến ngày tập
                      bool canDone =
                          pending && item.date.compareTo(Helper.today()) <= 0;
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.event),
                          title: Text(
                            '${item.activityName} • ${item.minutes} phút',
                          ),
                          subtitle: Text(
                            '${Helper.dayLabel(item.date)} lúc ${item.time} • $status',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (canDone)
                                IconButton(
                                  tooltip: 'Hoàn thành',
                                  onPressed: () => _onDone(item),
                                  icon: const Icon(Icons.check_circle),
                                ),
                              if (pending)
                                IconButton(
                                  tooltip: 'Bỏ qua',
                                  onPressed: () => _onSkip(item),
                                  icon: const Icon(Icons.skip_next),
                                ),
                              IconButton(
                                tooltip: 'Xóa',
                                onPressed: () => _onDelete(item.id!),
                                icon: const Icon(Icons.delete),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _onAdd() async {
    var result = await Navigator.pushNamed(context, '/schedule_add');
    if (result == true) {
      _loadSchedules();
    }
  }

  // Hoàn thành: đổi trạng thái và tự ghi vào nhật ký tập luyện
  void _onDone(Schedule item) async {
    int ret = await ScheduleRepository.updateStatus(item.id!, 2);
    if (ret > 0) {
      await ActivityLogRepository.add(
        ActivityLog(
          profileId: item.profileId,
          activityTypeId: item.activityTypeId,
          date: item.date,
          minutes: item.minutes,
        ),
      );
    }
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã hoàn thành và ghi vào nhật ký');
      _loadSchedules();
    } else {
      showMessage(context, 'Cập nhật thất bại');
    }
  }

  void _onSkip(Schedule item) async {
    int ret = await ScheduleRepository.updateStatus(item.id!, 3);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã bỏ qua buổi tập');
      _loadSchedules();
    } else {
      showMessage(context, 'Cập nhật thất bại');
    }
  }

  void _onDelete(int id) async {
    int ret = await ScheduleRepository.delete(id);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã xóa');
      _loadSchedules();
    } else {
      showMessage(context, 'Xóa thất bại');
    }
  }
}
