import 'package:flutter/material.dart';
import 'package:health_app/body_metric.dart';
import 'package:health_app/body_metric_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';

/// Thêm chỉ số: cân nặng, chiều cao (bắt buộc) và ghi chú (tùy chọn).
class MetricAddPage extends StatefulWidget {
  final String _title;
  const MetricAddPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _MetricAddPageState();
}

class _MetricAddPageState extends State<MetricAddPage> {
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  // final _heartRateController = TextEditingController();
  // final _systolicController = TextEditingController();
  // final _diastolicController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime _date = DateTime.now();
  TimeOfDay _time = TimeOfDay.now();
  String? _profileId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    // _heartRateController.dispose();
    // _systolicController.dispose();
    // _diastolicController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _loadData() async {
    if (!await SessionHelper.requireLogin(context)) return;
    String? id = await SessionHelper.profileId;
    BodyMetric? latest = await BodyMetricRepository.getLatest(id!);
    if (!mounted) return;
    setState(() {
      _profileId = id;
      if (latest != null) {
        _heightController.text = Helper.number(latest.height);
      }
    });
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
              TextFormField(
                controller: _weightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Cân nặng (kg) *'),
              ),
              TextFormField(
                controller: _heightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Chiều cao (cm) *',
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                title: const Text('Ngày đo'),
                subtitle: Text(Helper.displayDate(Helper.dateToString(_date))),
                onTap: _onPickDate,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.access_time),
                title: const Text('Giờ đo'),
                subtitle: Text(Helper.timeToString(_time)),
                onTap: _onPickTime,
              ),
              const Divider(height: 24),
              Text(
                'Ghi chú (không bắt buộc)',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              // giao diện nhập nhịp tim và huyết áp
              /*
              TextFormField(
                controller: _heartRateController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nhịp tim (nhịp/phút - bpm)',
                  hintText: 'Ví dụ: 75',
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _systolicController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Huyết áp tâm thu',
                        hintText: 'Ví dụ: 120',
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('/', style: TextStyle(fontSize: 20)),
                  ),
                  Expanded(
                    child: TextFormField(
                      controller: _diastolicController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Huyết áp tâm trương',
                        hintText: 'Ví dụ: 80',
                      ),
                    ),
                  ),
                ],
              ),
              */
              TextFormField(
                controller: _noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Ghi chú tình trạng lúc đo',
                  hintText: 'Ví dụ: Đo buổi sáng lúc nghỉ ngơi, sau khi tập...',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _onCancel,
                    label: const Text('Hủy'),
                    icon: const Icon(Icons.cancel),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _onSave,
                    label: const Text('Lưu'),
                    icon: const Icon(Icons.save),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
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

  void _onPickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
      });
    }
  }

  void _onPickTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _time,
    );
    if (picked != null) {
      setState(() {
        _time = picked;
      });
    }
  }

  void _onCancel() {
    Navigator.pop(context, false);
  }

  void _onSave() async {
    if (_profileId == null) return;
    double? w = Helper.parseDouble(_weightController.text);
    double? h = Helper.parseDouble(_heightController.text);
    if (w == null || h == null) {
      _setError('Vui lòng nhập số hợp lệ cho cân nặng và chiều cao');
      return;
    }
    if (w < 5 || w > 300) {
      _setError('Cân nặng phải từ 5 đến 300 kg');
      return;
    }
    if (h < 40 || h > 250) {
      _setError('Chiều cao phải từ 40 đến 250 cm');
      return;
    }

    // Tạm ẩn kiểm tra nhịp tim và huyết áp
    /*
    // Kiểm tra nhịp tim (nếu có nhập)
    int? heartRate;
    String hrText = _heartRateController.text.trim();
    if (hrText.isNotEmpty) {
      heartRate = int.tryParse(hrText);
      if (heartRate == null || heartRate < 30 || heartRate > 250) {
        _setError('Nhịp tim phải là số nguyên từ 30 đến 250 nhịp/phút');
        return;
      }
    }

    // Kiểm tra huyết áp (nếu nhập 1 chỉ số thì bắt buộc nhập đủ cả 2)
    int? systolic;
    int? diastolic;
    String sysText = _systolicController.text.trim();
    String diaText = _diastolicController.text.trim();
    if (sysText.isNotEmpty || diaText.isNotEmpty) {
      systolic = int.tryParse(sysText);
      diastolic = int.tryParse(diaText);
      if (systolic == null || diastolic == null) {
        _setError('Vui lòng nhập đủ cả huyết áp tâm thu và tâm trương');
        return;
      }
      if (systolic < 50 ||
          systolic > 260 ||
          diastolic < 30 ||
          diastolic > 160) {
        _setError('Chỉ số huyết áp không hợp lệ');
        return;
      }
      if (systolic <= diastolic) {
        _setError('Huyết áp tâm thu phải lớn hơn tâm trương');
        return;
      }
    }
    */

    String date = Helper.dateToString(_date);
    String time = Helper.timeToString(_time);
    if (Helper.isFuture(date, time)) {
      _setError('Thời điểm đo phải ở hiện tại');
      return;
    }

    String noteText = _noteController.text.trim();
    int ret = await BodyMetricRepository.add(
      BodyMetric(
        profileId: _profileId!,
        date: date,
        time: time,
        weight: w,
        height: h,
        // heartRate: heartRate,
        // systolic: systolic,
        // diastolic: diastolic,
        note: noteText.isEmpty ? null : noteText,
      ),
    );
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã lưu chỉ số');
      Navigator.pop(context, true);
    } else {
      _setError('Lưu thất bại');
    }
  }
}
