import 'package:flutter/material.dart';
import 'package:health_app/member.dart';
import 'package:health_app/member_repository.dart';
import 'package:health_app/session_helper.dart';

class ProfilePage extends StatefulWidget {
  final String _title;
  const ProfilePage({super.key, required this._title});
  @override
  State<StatefulWidget> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Member? _member;

  void _loadMember() async {
    if (!await SessionHelper.requireLogin(context)) return;
    String? memberId = await SessionHelper.memberId;
    Member? obj = await MemberRepository.getMemberById(memberId!);
    if (!mounted) return;
    if (obj == null) {
      // Tài khoản đã bị xóa: đăng xuất và quay về trang trước
      await SessionHelper.delete();
      if (!mounted) return;
      Navigator.pop(context);
      return;
    }
    setState(() {
      _member = obj;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadMember();
  }

  @override
  Widget build(BuildContext context) {
    // Chưa tải xong thì hiện dòng chữ chờ, tránh dùng _member! khi còn null
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: _member == null
          ? const Center(child: Text('Đang tải...'))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Table(
                children: [
                  TableRow(children: [Text('Id'), Text(_member!.id)]),
                  TableRow(children: [Text('Email'), Text(_member!.email)]),
                  TableRow(children: [Text('Tên'), Text(_member!.givenName)]),
                  TableRow(children: [Text('Họ'), Text(_member!.surname)]),
                  TableRow(
                    children: [Text('Vai trò'), Text(_member!.roleName ?? '')],
                  ),
                ],
              ),
            ),
    );
  }
}
