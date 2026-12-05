import 'package:flutter/material.dart';
import 'package:health_app/role.dart';
import 'package:health_app/role_repository.dart';
import 'package:health_app/session_helper.dart';

class RolePage extends StatefulWidget {
  final String _title;
  const RolePage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _RolePageState();
}

class _RolePageState extends State<RolePage> {
  List<Role> _roles = [];

  @override
  void initState() {
    super.initState();
    _loadRoles();
  }

  void _loadRoles() async {
    // Chỉ admin được xem vai trò
    if (!await SessionHelper.requireAdmin(context)) return;
    var data = await RoleRepository.getRoles();
    setState(() {
      _roles = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: ListView.builder(
        itemCount: _roles.length,
        itemBuilder: (context, index) {
          Role item = _roles[index];
          return ListTile(
            leading: Text(item.id.toString()),
            title: Text(item.name),
          );
        },
      ),
    );
  }
}
