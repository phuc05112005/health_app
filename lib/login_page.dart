import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/material.dart';
import 'package:health_app/email_helper.dart';
import 'package:health_app/health_profile.dart';
import 'package:health_app/health_profile_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/member.dart';
import 'package:health_app/member_repository.dart';
import 'package:health_app/session_helper.dart';
import 'package:health_app/verify_otp_page.dart';

class LoginPage extends StatefulWidget {
  final String _title;
  const LoginPage({super.key, required this._title});
  @override
  State<StatefulWidget> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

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
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Mật khẩu'),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _isLoading
                      ? null
                      : () => Navigator.pushNamed(context, '/forgot_password'),
                  child: const Text('Quên mật khẩu?'),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _onCancel,
                    label: const Text('Hủy'),
                    icon: const Icon(Icons.cancel),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _onLogin,
                    label: Text(_isLoading ? 'Đang xử lý...' : 'Đăng nhập'),
                    icon: const Icon(Icons.login),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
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
    String email = _emailController.text.trim().toLowerCase();
    String password = _passwordController.text.trim();
    if (email.isEmpty || password.isEmpty) {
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
      return;
    }
    if (!BCrypt.checkpw(password, member.password)) {
      setState(() {
        _error = "Mật khẩu không đúng";
      });
      return;
    }

    // Nếu tài khoản đăng ký mới nhưng chưa xác thực OTP thì gửi mã mới để xác thực
    if (member.isVerified == 0) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
      String newOtp = EmailHelper.generateOtp();
      await MemberRepository.updateOtp(member.id, newOtp);
      await EmailHelper.sendOtp(
        toEmail: member.email,
        otp: newOtp,
        title: 'Xác thực tài khoản',
      );
      if (!mounted) return;
      setState(() => _isLoading = false);

      var verified = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (context) => VerifyOtpPage(member: member)),
      );
      if (!mounted) return;
      if (verified == true) {
        Navigator.pop(context, true);
      }
      return;
    }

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
    await SessionHelper.save(member);
    await SessionHelper.saveProfile(profile);
    if (!mounted) return;
    showMessage(context, 'Đăng nhập thành công');
    Navigator.pop(context, true);
  }
}
