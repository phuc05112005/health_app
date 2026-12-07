import 'package:flutter/material.dart';
import 'package:health_app/health_profile.dart';
import 'package:health_app/health_profile_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';

class HealthProfilePage extends StatefulWidget {
  final String _title;
  const HealthProfilePage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _HealthProfilePageState();
}

class _HealthProfilePageState extends State<HealthProfilePage> {
  List<HealthProfile> _items = [];
  String? _currentId;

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
                return Card(
                  child: ListTile(
                    leading: Icon(
                      isCurrent ? Icons.check_circle : Icons.person,
                    ),
                    title: Text(item.name),
                    subtitle: Text(
                      '${item.relationship} • ${item.age} tuổi'
                      '${isCurrent ? ' • Đang xem' : ''}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!isCurrent)
                          IconButton(
                            tooltip: 'Đổi hồ sơ',
                            onPressed: () => _onSelect(item),
                            icon: const Icon(Icons.swap_horiz),
                          ),
                        IconButton(
                          tooltip: 'Sửa',
                          onPressed: () => _onEdit(item),
                          icon: const Icon(Icons.edit),
                        ),
                        IconButton(
                          tooltip: 'Xóa',
                          onPressed: () => _onDelete(item),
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

  // Đổi hồ sơ đang xem: toàn bộ dữ liệu trong app sẽ tải lại theo hồ sơ này
  void _onSelect(HealthProfile item) async {
    await SessionHelper.saveProfile(item);
    if (!mounted) return;
    showMessage(context, 'Đang xem hồ sơ ${item.name}');
    _loadItems();
  }

  // Hỏi xác nhận rồi xóa hồ sơ cùng toàn bộ dữ liệu con. Không xóa hồ sơ cuối cùng.
  void _onDelete(HealthProfile item) async {
    if (_items.length <= 1) {
      showMessage(context, 'Không thể xóa hồ sơ duy nhất của tài khoản');
      return;
    }
    bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Xóa hồ sơ ${item.name}?'),
        content: const Text(
          'Toàn bộ kế hoạch, buổi tập, chỉ số cơ thể và mục tiêu của hồ sơ này sẽ bị xóa.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    int ret = await HealthProfileRepository.delete(item.id);
    if (!mounted) return;
    if (ret > 0) {
      // Xóa đúng hồ sơ đang xem thì chuyển sang hồ sơ đầu tiên còn lại
      if (item.id == _currentId) {
        String? mid = await SessionHelper.memberId;
        HealthProfile? first = await HealthProfileRepository.getFirstByMember(
          mid!,
        );
        if (first != null) {
          await SessionHelper.saveProfile(first);
        }
      }
      if (!mounted) return;
      showMessage(context, 'Đã xóa hồ sơ ${item.name}');
      _loadItems();
    } else if (ret == -1) {
      showMessage(context, 'Không thể xóa hồ sơ duy nhất của tài khoản');
    } else {
      showMessage(context, 'Xóa thất bại');
    }
  }
}
