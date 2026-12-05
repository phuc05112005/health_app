import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/material.dart';
import 'package:health_app/health_profile.dart';
import 'package:health_app/health_profile_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/member.dart';
import 'package:health_app/member_repository.dart';
import 'package:health_app/session_helper.dart';

class LoginPage extends StatefulWidget {
  final String _title;
  const LoginPage({super.key, required this._title});
  @override
  State<StatefulWidget> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          child: Column(
            children: [
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(labelText: 'Email'),
              ),
              TextFormField(
                controller: _passwordController,
                obscureText: true, // ẩn mật khẩu khi gõ
                decoration: InputDecoration(labelText: 'Mật khẩu'),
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
                    onPressed: _onLogin,
                    label: Text('Đăng nhập'),
                    icon: Icon(Icons.login),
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

  void _onCancel() {
    Navigator.pop(context, false);
  }

  void _onLogin() async {
    // Email luôn so sánh ở dạng chữ thường
    String email = _emailController.text.trim().toLowerCase();
    if (email.isEmpty || _passwordController.text.isEmpty) {
      setState(() {
        _error = "Vui lòng nhập email và mật khẩu";
      });
      return;
    }
    Member? member = await MemberRepository.getMemberByEmail(email);
    if (!mounted) return;
    if (member == null) {
      setState(() {
        _error = "Email không đúng";
      });
    } else {
      if (BCrypt.checkpw(_passwordController.text.trim(), member.password)) {
        // Mặc định xem hồ sơ "Bản thân" (hồ sơ đầu tiên của tài khoản)
        HealthProfile? profile = await HealthProfileRepository.getFirstByMember(
          member.id,
        );
        if (!mounted) return;
        if (profile == null) {
          setState(() {
            _error = "Tài khoản chưa có hồ sơ sức khỏe";
          });
          return;
        }
        _error = null;
        await SessionHelper.save(member);
        await SessionHelper.saveProfile(profile);
        if (!mounted) return;
        showMessage(context, 'Đăng nhập thành công');
        Navigator.pop(context, true);
      } else {
        setState(() {
          _error = "Mật khẩu không đúng";
        });
      }
    }
  }
}
