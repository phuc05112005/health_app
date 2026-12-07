import 'package:flutter/material.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';
import 'package:health_app/status.dart';
import 'package:health_app/status_repository.dart';
import 'package:health_app/workout_session.dart';
import 'package:health_app/workout_session_repository.dart';

/// Admin: xem buổi tập của mọi hồ sơ/thành viên, cập nhật trạng thái,
/// tìm theo tên hồ sơ/thành viên, lọc theo ngày, xem chi tiết.
class AdminSessionPage extends StatefulWidget {
  final String _title;
  const AdminSessionPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _AdminSessionPageState();
}

class _AdminSessionPageState extends State<AdminSessionPage> {
  final TextEditingController _searchController = TextEditingController();
  List<WorkoutSession> _items = [];
  List<Status> _statuses = [];
  String? _date; // yyyy-MM-dd, null là không lọc ngày

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadData() async {
    if (!await SessionHelper.requireAdmin(context)) return;
    var statuses = await StatusRepository.getStatuses();
    var data = await WorkoutSessionRepository.getAll(
      keyword: _searchController.text,
      date: _date,
    );
    if (!mounted) return;
    setState(() {
      _statuses = statuses;
      _items = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: TextField(
              controller: _searchController,
              onChanged: (_) {
                setState(() {});
                _loadData();
              },
              decoration: InputDecoration(
                hintText: 'Tìm theo tên hồ sơ hoặc thành viên',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Xóa từ khóa',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                          _loadData();
                        },
                      ),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _onPickDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    _date == null
                        ? 'Lọc theo ngày'
                        : 'Ngày ${Helper.displayDate(_date!)}',
                  ),
                ),
                if (_date != null)
                  IconButton(
                    tooltip: 'Bỏ lọc ngày',
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      setState(() {
                        _date = null;
                      });
                      _loadData();
                    },
                  ),
              ],
            ),
          ),
          Expanded(
            child: _items.isEmpty
                ? const Center(child: Text('Không có buổi tập'))
                : SingleChildScrollView(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('Hồ sơ')),
                          DataColumn(label: Text('Thành viên')),
                          DataColumn(label: Text('Ngày')),
                          DataColumn(label: Text('Giờ')),
                          DataColumn(label: Text('Phút')),
                          DataColumn(label: Text('Calo')),
                          DataColumn(label: Text('Trạng thái')),
                          DataColumn(label: Text('Lệnh')),
                        ],
                        rows: _items.map(_buildRow).toList(),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  DataRow _buildRow(WorkoutSession item) {
    return DataRow(
      cells: [
        DataCell(Text(item.profileName ?? '')),
        DataCell(Text(item.memberName ?? '')),
        DataCell(Text(Helper.displayDate(item.date))),
        DataCell(Text(item.time)),
        DataCell(Text('${item.totalMinutes}')),
        DataCell(Text(item.totalCalories.toStringAsFixed(0))),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<int>(
                value: item.statusId,
                items: _statuses.map((status) {
                  return DropdownMenuItem<int>(
                    value: status.id,
                    child: Text(status.name),
                  );
                }).toList(),
                onChanged: (int? value) {
                  if (value != null && value != item.statusId) {
                    _onChangeStatus(item, value);
                  }
                },
              ),
              if (item.isOverdue)
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Text('Quá hạn', style: TextStyle(color: Colors.red)),
                ),
            ],
          ),
        ),
        DataCell(
          ElevatedButton.icon(
            onPressed: () => _onDetails(item.id!),
            label: const Text('Chi tiết'),
            icon: const Icon(Icons.info_outline),
          ),
        ),
      ],
    );
  }

  void _onPickDate() async {
    DateTime initial = _date == null ? DateTime.now() : DateTime.parse(_date!);
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _date = Helper.dateToString(picked);
      });
      _loadData();
    }
  }

  void _onChangeStatus(WorkoutSession item, int statusId) async {
    int ret = await WorkoutSessionRepository.updateStatus(item.id!, statusId);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã cập nhật trạng thái');
    } else {
      showMessage(context, 'Cập nhật thất bại');
    }
    _loadData();
  }

  void _onDetails(int id) async {
    await Navigator.pushNamed(context, '/session_details', arguments: id);
    _loadData();
  }
}
