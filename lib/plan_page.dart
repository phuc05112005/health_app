import 'package:flutter/material.dart';
import 'package:health_app/activity_log.dart';
import 'package:health_app/activity_log_repository.dart';
import 'package:health_app/health_calc.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/plan.dart';
import 'package:health_app/plan_repository.dart';
import 'package:health_app/session_helper.dart';

/// Kế hoạch hôm nay (giống Cart của mẫu). Nút "Ghi nhật ký" giống Checkout.
class PlanPage extends StatefulWidget {
  final String _title;
  const PlanPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _PlanPageState();
}

class _PlanPageState extends State<PlanPage> {
  String? _profileName;
  String? _profileId;
  List<Plan> _plans = [];

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  void _loadPlans() async {
    if (!await SessionHelper.requireLogin(context)) return;
    String? id = await SessionHelper.profileId;
    String? name = await SessionHelper.profileName;
    var data = await PlanRepository.getPlans(id!);
    if (!mounted) return;
    setState(() {
      _profileName = name;
      _profileId = id;
      _plans = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    int totalMinutes = 0;
    double totalCalories = 0;
    for (Plan item in _plans) {
      totalMinutes += item.minutes;
      totalCalories += HealthCalc.calories(item.minutes, item.caloPerMinute ?? 0);
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _profileName == null
              ? widget._title
              : '${widget._title} (${_profileName})',
        ),
      ),
      body: _plans.isEmpty
          ? const Center(
              child: Text('Kế hoạch trống. Hãy thêm bài tập từ trang chủ'),
            )
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Bài tập')),
                        DataColumn(label: Text('Số phút')),
                        DataColumn(label: Text('Calo')),
                        DataColumn(label: Text('Lệnh')),
                      ],
                      rows: _plans.map((item) {
                        double calo = HealthCalc.calories(
                          item.minutes,
                          item.caloPerMinute ?? 0,
                        );
                        return DataRow(
                          cells: [
                            DataCell(Text(item.activityName ?? '')),
                            DataCell(
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () =>
                                        _onUpdate(item, item.minutes - 5),
                                    icon: const Icon(Icons.remove),
                                  ),
                                  Text('${item.minutes}'),
                                  IconButton(
                                    onPressed: () =>
                                        _onUpdate(item, item.minutes + 5),
                                    icon: const Icon(Icons.add),
                                  ),
                                ],
                              ),
                            ),
                            DataCell(Text(calo.toStringAsFixed(0))),
                            DataCell(
                              ElevatedButton.icon(
                                onPressed: () => _onDelete(item.id!),
                                label: const Text('Xóa'),
                                icon: const Icon(Icons.delete),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tổng thời gian: $totalMinutes phút'),
                        Text('Calo dự kiến: ${totalCalories.toStringAsFixed(0)}'),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: _onCheckout,
                          label: const Text('Ghi nhật ký'),
                          icon: const Icon(Icons.check),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // Mỗi lần bấm cộng/trừ 5 phút, tối thiểu 5 và tối đa 600 phút
  void _onUpdate(Plan item, int minutes) async {
    if (minutes < 5 || minutes > 600) return;
    int ret = await PlanRepository.updateMinutes(item.id!, minutes);
    if (!mounted) return;
    if (ret > 0) {
      _loadPlans();
    } else {
      showMessage(context, 'Cập nhật thất bại');
    }
  }

  void _onDelete(int id) async {
    int ret = await PlanRepository.delete(id);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã xóa');
      _loadPlans();
    } else {
      showMessage(context, 'Xóa thất bại');
    }
  }

  // Chuyển kế hoạch thành nhật ký tập luyện của hôm nay rồi xóa kế hoạch
  void _onCheckout() async {
    if (_plans.isEmpty) return;
    for (Plan item in _plans) {
      await ActivityLogRepository.add(
        ActivityLog(
          profileId: _profileId!,
          activityTypeId: item.activityTypeId,
          date: Helper.today(),
          minutes: item.minutes,
        ),
      );
    }
    int ret = await PlanRepository.clear(_profileId!);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã ghi vào nhật ký tập luyện');
      _loadPlans();
    } else {
      showMessage(context, 'Ghi nhật ký thất bại');
    }
  }
}
