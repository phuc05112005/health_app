import 'package:flutter/material.dart';
import 'package:health_app/health_profile.dart';
import 'package:health_app/health_profile_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';

/// Hồ sơ sức khỏe của bản thân và người thân: chọn hồ sơ đang xem, thêm, sửa, xóa.
class HealthProfilePage extends StatefulWidget {
  final String _title;
  const HealthProfilePage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _HealthProfilePageState();
}

class _HealthProfilePageState extends State<HealthProfilePage> {
  List<HealthProfile> _items = [];
  String? _currentId;
  String? _confirmId; // hồ sơ đang chờ bấm xóa lần hai

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  void _loadItems() async {
    if (!await SessionHelper.requireLogin(context)) return;
    String? mid = await SessionHelper.memberId;
    String? pid = await SessionHelper.profileId;
    var data = await HealthProfileRepository.getByMember(mid!);
    if (!mounted) return;
    setState(() {
      _items = data;
      _currentId = pid;
      _confirmId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: ElevatedButton.icon(
              onPressed: _onAdd,
              label: const Text('Thêm người thân'),
              icon: const Icon(Icons.person_add),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                HealthProfile item = _items[index];
                bool isCurrent = item.id == _currentId;
                bool isSelf = item.relationship == 'Bản thân';
                return Card(
                  child: ListTile(
                    leading: Icon(isCurrent ? Icons.check_circle : Icons.person),
                    title: Text(item.name),
                    subtitle: Text(
                      _confirmId == item.id
                          ? 'Xóa sẽ mất toàn bộ dữ liệu sức khỏe. Bấm xóa lần nữa để xác nhận'
                          : '${item.relationship} • ${item.age} tuổi'
                                '${isCurrent ? ' • Đang xem' : ''}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!isCurrent)
                          IconButton(
                            tooltip: 'Xem hồ sơ này',
                            onPressed: () => _onSelect(item),
                            icon: const Icon(Icons.swap_horiz),
                          ),
                        IconButton(
                          tooltip: 'Sửa',
                          onPressed: () => _onEdit(item),
                          icon: const Icon(Icons.edit),
                        ),
                        // Không xóa hồ sơ "Bản thân" và hồ sơ đang xem
                        if (!isSelf && !isCurrent)
                          IconButton(
                            tooltip: 'Xóa',
                            onPressed: () => _onDelete(item),
                            icon: Icon(
                              Icons.delete,
                              color: _confirmId == item.id ? Colors.red : null,
                            ),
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
    var result = await Navigator.pushNamed(context, '/health_profile_add');
    if (result == true) {
      _loadItems();
    }
  }

  void _onEdit(HealthProfile item) async {
    var result = await Navigator.pushNamed(
      context,
      '/health_profile_add',
      arguments: item.id,
    );
    if (result == true) {
      _loadItems();
    }
  }

  // Chuyển hồ sơ đang xem: các trang kế hoạch, lịch, nhật ký... sẽ dùng hồ sơ này
  void _onSelect(HealthProfile item) async {
    await SessionHelper.saveProfile(item);
    if (!mounted) return;
    showMessage(context, 'Đang xem hồ sơ ${item.name}');
    _loadItems();
  }

  // Bấm lần đầu để cảnh báo, bấm lần hai mới xóa
  void _onDelete(HealthProfile item) async {
    if (_confirmId != item.id) {
      setState(() {
        _confirmId = item.id;
      });
      return;
    }
    int ret = await HealthProfileRepository.delete(item.id);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã xóa hồ sơ ${item.name}');
      _loadItems();
    } else {
      showMessage(context, 'Xóa thất bại');
    }
  }
}
