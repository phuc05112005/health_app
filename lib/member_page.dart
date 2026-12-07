import 'package:flutter/material.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/member.dart';
import 'package:health_app/member_repository.dart';
import 'package:health_app/session_helper.dart';

class MemberPage extends StatefulWidget {
  final String _title;
  const MemberPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _MemberPageState();
}

class _MemberPageState extends State<MemberPage> {
  List<Member> _members = [];
  String? _myId;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  void _loadMembers() async {
    // Chỉ admin được xem danh sách thành viên
    if (!await SessionHelper.requireAdmin(context)) return;
    var data = await MemberRepository.getMembers();
    String? myId = await SessionHelper.memberId;
    if (!mounted) return;
    setState(() {
      _members = data;
      _myId = myId;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      // Cuộn hai chiều để bảng không bị tràn trên điện thoại
      body: SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text("Email")),
              DataColumn(label: Text("Tên")),
              DataColumn(label: Text("Họ")),
              DataColumn(label: Text("Vai trò")),
              DataColumn(label: Text("Lệnh")),
            ],
            rows: _members.map((item) {
              return DataRow(
                cells: [
                  DataCell(Text(item.email)),
                  DataCell(Text(item.givenName)),
                  DataCell(Text(item.surname)),
                  DataCell(Text(item.roleName ?? '')),
                  DataCell(
                    ElevatedButton.icon(
                      // Không cho admin tự xóa chính mình
                      onPressed: item.id == _myId
                          ? null
                          : () => _onDelete(item),
                      label: const Text('Xóa'),
                      icon: const Icon(Icons.delete),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  void _onDelete(Member item) async {
    bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Xóa thành viên ${item.email}?'),
        content: const Text(
          'Toàn bộ hồ sơ sức khỏe và dữ liệu của thành viên này sẽ bị xóa.',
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
    if (item.id == _myId) return; // chặn admin tự xóa chính mình
    int ret = await MemberRepository.delete(item.id);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã xóa');
      _loadMembers();
    } else {
      showMessage(context, 'Xóa thất bại');
    }
  }
}
