import 'package:flutter/material.dart';
import 'package:health_app/activity_type.dart';
import 'package:health_app/activity_type_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';

/// Quản lý thư viện bài tập (chỉ admin): xem, thêm, xóa.
class ActivityTypePage extends StatefulWidget {
  final String _title;
  const ActivityTypePage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _ActivityTypePageState();
}

class _ActivityTypePageState extends State<ActivityTypePage> {
  List<ActivityType> _items = [];

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  void _loadItems() async {
    // Chỉ admin được quản lý bài tập
    if (!await SessionHelper.requireAdmin(context)) return;
    var data = await ActivityTypeRepository.getActivityTypes();
    if (!mounted) return;
    setState(() {
      _items = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: ElevatedButton.icon(
                onPressed: _onAdd,
                label: const Text('Thêm bài tập'),
                icon: const Icon(Icons.add),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Tên')),
                  DataColumn(label: Text('Nhóm')),
                  DataColumn(label: Text('Calo/phút')),
                  DataColumn(label: Text('Mức độ')),
                  DataColumn(label: Text('Lệnh')),
                ],
                rows: _items.map((item) {
                  return DataRow(
                    cells: [
                      DataCell(Text(item.name)),
                      DataCell(Text(item.categoryName ?? '')),
                      DataCell(Text(Helper.number(item.caloPerMinute))),
                      DataCell(Text(item.intensity)),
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
          ],
        ),
      ),
    );
  }

  void _onAdd() async {
    var result = await Navigator.pushNamed(context, '/activity_type_add');
    if (result == true) {
      _loadItems();
    }
  }

  void _onDelete(int id) async {
    // Bài tập đang được dùng thì không cho xóa để khỏi mất dữ liệu của người dùng
    int usage = await ActivityTypeRepository.countUsage(id);
    if (!mounted) return;
    if (usage > 0) {
      showMessage(
        context,
        'Không thể xóa: bài tập đang có trong kế hoạch, nhật ký hoặc lịch tập',
      );
      return;
    }
    int ret = await ActivityTypeRepository.delete(id);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã xóa');
      _loadItems();
    } else {
      showMessage(context, 'Xóa thất bại');
    }
  }
}
