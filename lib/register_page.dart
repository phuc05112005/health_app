import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/material.dart';
import 'package:health_app/health_profile.dart';
import 'package:health_app/health_profile_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/member.dart';
import 'package:health_app/member_repository.dart';
import 'package:health_app/role.dart';
import 'package:health_app/role_repository.dart';

class RegisterPage extends StatefulWidget {
  final String _title;
  const RegisterPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _givenNameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _birthYearController = TextEditingController();
  String? _error;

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
                controller: _emailController,
                decoration: InputDecoration(labelText: 'Email'),
              ),
              TextFormField(
                controller: _passwordController,
                obscureText: true, // ẩn mật khẩu khi gõ
                decoration: InputDecoration(
                  labelText: 'Mật khẩu (ít nhất 6 ký tự)',
                ),
              ),
              TextFormField(
                controller: _givenNameController,
                decoration: InputDecoration(labelText: 'Tên'),
              ),
              TextFormField(
                controller: _surnameController,
                decoration: InputDecoration(labelText: 'Họ'),
              ),
              TextFormField(
                controller: _birthYearController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Năm sinh (ví dụ 2000)'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _onCancel,
                    label: Text('Hủy'),
                    icon: Icon(Icons.cancel),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _onRegister,
                    label: Text('Đăng ký'),
                    icon: Icon(Icons.save),
                  ),
                ],
              ),
              if (_error != null) Text(_error!),
            ],
          ),
        ),
      ),
    );
  }

  void _onCancel() async {
    Navigator.pop(context, false);
  }

  void _onRegister() async {
    // Kiểm tra dữ liệu nhập. Email lưu ở dạng chữ thường.
    String email = _emailController.text.trim().toLowerCase();
    String password = _passwordController.text.trim();
    int? birthYear = Helper.parseInt(_birthYearController.text);
    if (!email.contains('@') ||
        password.length < 6 ||
        _givenNameController.text.trim().isEmpty ||
        _surnameController.text.trim().isEmpty) {
      setState(() {
        _error = "Nhập email hợp lệ, mật khẩu từ 6 ký tự, đủ họ và tên";
      });
      return;
    }
    if (birthYear == null ||
        birthYear < 1900 ||
        birthYear > DateTime.now().year) {
      setState(() {
        _error = "Năm sinh không hợp lệ";
      });
      return;
    }
    Role? role = await RoleRepository.getRoleByName('member');
    if (role == null) return;
    Member obj = Member(
      id: Helper.randomString(32),
      roleId: role.id,
      roleName: null,
      email: email,
      password: BCrypt.hashpw(password, BCrypt.gensalt()),
      givenName: _givenNameController.text.trim(),
      surname: _surnameController.text.trim(),
    );
    // Mỗi tài khoản có sẵn một hồ sơ sức khỏe "Bản thân"
    HealthProfile profile = HealthProfile(
      id: Helper.randomString(32),
      memberId: obj.id,
      name: '${obj.givenName} ${obj.surname}',
      relationship: 'Bản thân',
      birthYear: birthYear,
    );
    int ret = 0;
    try {
      ret = await MemberRepository.add(obj);
      if (ret > 0) {
        ret = await HealthProfileRepository.add(profile);
      }
    } catch (ex) {
      debugPrint(ex.toString()); // thường do email đã tồn tại
      ret = 0;
    }
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đăng ký thành công');
      Navigator.pop(context, true);
    } else {
      setState(() {
        _error = "Đăng ký thất bại (email có thể đã tồn tại)";
      });
    }
  }
}
