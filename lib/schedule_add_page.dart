import 'package:flutter/material.dart';
import 'package:health_app/activity_type.dart';
import 'package:health_app/activity_type_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/schedule.dart';
import 'package:health_app/schedule_repository.dart';
import 'package:health_app/session_helper.dart';

/// Trang thêm lịch tập. Có thể nhận id bài tập qua arguments để chọn sẵn.
class ScheduleAddPage extends StatefulWidget {
  final String _title;
  const ScheduleAddPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _ScheduleAddPageState();
}

class _ScheduleAddPageState extends State<ScheduleAddPage> {
  final _timeController = TextEditingController(text: '18:00');
  final _minutesController = TextEditingController(text: '30');
  List<ActivityType> _types = [];
  final List<String> _days = Helper.nextDays(7);
  int? _typeId;
  String _date = Helper.today();
  bool _repeat = false;
  bool _loaded = false;
  String? _error;

  void _loadData(int? selectedId) async {
    if (!await SessionHelper.requireLogin(context)) return;
    var types = await ActivityTypeRepository.getActivityTypes();
    if (!mounted) return;
    setState(() {
      _types = types;
      _typeId = selectedId;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    Object? args = ModalRoute.of(context)!.settings.arguments;
    _loadData(args is int ? args : null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Bài tập', style: Theme.of(context).textTheme.titleMedium),
              Wrap(
                spacing: 8,
                children: _types.map((item) {
                  return FilterChip(
                    label: Text(item.name),
                    selected: _typeId == item.id,
                    onSelected: (bool selected) {
                      setState(() {
                        _typeId = item.id;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text('Ngày tập', style: Theme.of(context).textTheme.titleMedium),
              Wrap(
                spacing: 8,
                children: _days.map((day) {
                  return FilterChip(
                    label: Text(Helper.dayLabel(day)),
                    selected: _date == day,
                    onSelected: (bool selected) {
                      setState(() {
                        _date = day;
                      });
                    },
                  );
                }).toList(),
              ),
              TextFormField(
                controller: _timeController,
                decoration: InputDecoration(labelText: 'Giờ tập (HH:mm, ví dụ 06:30)'),
              ),
              TextFormField(
                controller: _minutesController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Số phút'),
              ),
              const SizedBox(height: 8),
              FilterChip(
                label: Text('Lặp lại hàng ngày trong 7 ngày'),
                selected: _repeat,
                onSelected: (bool selected) {
                  setState(() {
                    _repeat = selected;
                  });
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _onCancel,
                    label: Text('Hủy'),
                    icon: Icon(Icons.cancel),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _onSave,
                    label: Text('Lưu'),
                    icon: Icon(Icons.save),
                  ),
                ],
              ),
              if (_error != null) Text(_error!),
            ],
          ),
        ),
      ),
    );
  }

  void _setError(String msg) {
    setState(() {
      _error = msg;
    });
  }

  void _onCancel() {
    Navigator.pop(context, false);
  }

  void _onSave() async {
    if (_typeId == null) {
      _setError('Hãy chọn một bài tập');
      return;
    }
    String? time = Helper.normalizeTime(_timeController.text);
    if (time == null) {
      _setError('Giờ không hợp lệ, nhập dạng HH:mm (ví dụ 06:30)');
      return;
    }
    int? minutes = Helper.parseInt(_minutesController.text);
    if (minutes == null || minutes < 5 || minutes > 600) {
      _setError('Số phút phải từ 5 đến 600');
      return;
    }
    if (_date == Helper.today() && time.compareTo(Helper.nowTime()) <= 0) {
      _setError('Giờ này đã qua, hãy chọn giờ khác hoặc ngày khác');
      return;
    }
    String? profileId = await SessionHelper.profileId;
    if (profileId == null) return;
    int count = _repeat ? 7 : 1;
    int saved = 0;
    for (int i = 0; i < count; i++) {
      int ret = await ScheduleRepository.add(
        Schedule(
          profileId: profileId,
          activityTypeId: _typeId!,
          statusId: 1,
          date: Helper.addDays(_date, i),
          time: time,
          minutes: minutes,
        ),
      );
      if (ret > 0) saved++;
    }
    if (!mounted) return;
    if (saved == count) {
      showMessage(context, 'Đã thêm $saved buổi vào lịch tập');
      Navigator.pop(context, true);
    } else {
      _setError('Lưu lịch tập thất bại');
    }
  }
}
