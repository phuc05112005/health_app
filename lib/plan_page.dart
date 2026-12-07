import 'package:flutter/material.dart';
import 'package:health_app/health_calc.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/plan.dart';
import 'package:health_app/plan_repository.dart';
import 'package:health_app/session_helper.dart';
import 'package:health_app/workout_session_repository.dart';

/// Kế hoạch tập (giống Cart của Trek Bikes). Nút "Chốt buổi tập" giống Checkout.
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
      totalCalories += HealthCalc.calories(
        item.minutes,
        item.caloPerMinute ?? 0,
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
                        Text(
                          'Calo ước tính: ${totalCalories.toStringAsFixed(0)}',
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: _onCheckout,
                          label: const Text('Chốt buổi tập'),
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

  // Chốt buổi tập: chọn ngày, giờ, ghi chú và 1 trong 2 hình thức
  // (Lưu & Hoàn thành ngay = statusId 2, Đặt lịch chờ tập = statusId 1).
  void _onCheckout() async {
    if (_plans.isEmpty || _profileId == null) return;
    DateTime date = DateTime.now();
    TimeOfDay time = TimeOfDay.now();
    final noteController = TextEditingController();
    String? error;
    int? statusId = await showDialog<int>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            // Kiểm tra rồi đóng hộp thoại với trạng thái đã chọn
            void submit(int status) {
              String d = Helper.dateToString(date);
              String t = Helper.timeToString(time);
              if (status == 2 && Helper.isFuture(d, t)) {
                setLocal(() {
                  error = 'Không thể hoàn thành buổi tập ở tương lai, hãy chọn "Đặt lịch chờ tập"';
                });
                return;
              }
              Navigator.pop(ctx, status);
            }

            return AlertDialog(
              title: const Text('Chốt buổi tập'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_today),
                      title: const Text('Ngày tập'),
                      subtitle: Text(
                        Helper.displayDate(Helper.dateToString(date)),
                      ),
                      onTap: () async {
                        DateTime? picked = await showDatePicker(
                          context: ctx,
                          initialDate: date,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setLocal(() {
                            date = picked;
                            error = null;
                          });
                        }
                      },
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.access_time),
                      title: const Text('Giờ tập'),
                      subtitle: Text(Helper.timeToString(time)),
                      onTap: () async {
                        TimeOfDay? picked = await showTimePicker(
                          context: ctx,
                          initialTime: time,
                        );
                        if (picked != null) {
                          setLocal(() {
                            time = picked;
                            error = null;
                          });
                        }
                      },
                    ),
                    TextField(
                      controller: noteController,
                      decoration: const InputDecoration(
                        labelText: 'Ghi chú (tùy chọn)',
                      ),
                    ),
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                ),
              ),
              actionsOverflowButtonSpacing: 4,
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Hủy'),
                ),
                OutlinedButton(
                  onPressed: () => submit(1),
                  child: const Text('Đặt lịch chờ tập'),
                ),
                ElevatedButton(
                  onPressed: () => submit(2),
                  child: const Text('Lưu & Hoàn thành ngay'),
                ),
              ],
            );
          },
        );
      },
    );
    if (statusId == null) return;
    String note = noteController.text.trim();
    int ret = await WorkoutSessionRepository.checkout(
      profileId: _profileId!,
      statusId: statusId,
      date: Helper.dateToString(date),
      time: Helper.timeToString(time),
      note: note.isEmpty ? null : note,
    );
    if (!mounted) return;
    if (ret > 0) {
      showMessage(
        context,
        statusId == 2 ? 'Đã lưu buổi tập hoàn thành' : 'Đã đặt lịch buổi tập',
      );
      _loadPlans();
    } else {
      showMessage(context, 'Chốt buổi tập thất bại');
    }
  }
}
