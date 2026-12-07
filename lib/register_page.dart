import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/material.dart';
import 'package:health_app/email_helper.dart';
import 'package:health_app/health_profile.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/member.dart';
import 'package:health_app/member_repository.dart';
import 'package:health_app/role.dart';
import 'package:health_app/role_repository.dart';
import 'package:health_app/verify_otp_page.dart';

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
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _givenNameController.dispose();
    _surnameController.dispose();
    _birthYearController.dispose();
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
                decoration: const InputDecoration(
                  labelText: 'Mật khẩu (ít nhất 6 ký tự)',
                ),
              ),
              TextFormField(
                controller: _givenNameController,
                decoration: const InputDecoration(labelText: 'Tên'),
              ),
              TextFormField(
                controller: _surnameController,
                decoration: const InputDecoration(labelText: 'Họ'),
              ),
              TextFormField(
                controller: _birthYearController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Năm sinh'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _onCancel,
                    label: const Text('Hủy'),
                    icon: const Icon(Icons.cancel),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _onRegister,
                    label: Text(_isLoading ? 'Đang gửi OTP...' : 'Đăng ký'),
                    icon: const Icon(Icons.save),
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

  void _onRegister() async {
    String email = _emailController.text.trim().toLowerCase();
    String password = _passwordController.text.trim();
    String givenName = _givenNameController.text.trim();
    String surname = _surnameController.text.trim();
    int? birthYear = Helper.parseInt(_birthYearController.text);

    if (!email.contains('@') ||
        password.length < 6 ||
        givenName.isEmpty ||
        surname.isEmpty) {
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

    Member? existing = await MemberRepository.getMemberByEmail(email);
    if (!mounted) return;
    if (existing != null) {
      setState(() {
        _error = "Email này đã được đăng ký";
      });
      return;
    }

    Role? role = await RoleRepository.getRoleByName('member');
    if (role == null) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    String otp = EmailHelper.generateOtp();
    Member obj = Member(
      id: Helper.randomString(32),
      roleId: role.id,
      roleName: role.name,
      email: email,
      password: BCrypt.hashpw(password, BCrypt.gensalt()),
      givenName: givenName,
      surname: surname,
      isVerified: 0,
      otp: otp,
    );

    HealthProfile profile = HealthProfile(
      id: Helper.randomString(32),
      memberId: obj.id,
      name: '$givenName $surname',
      relationship: 'Bản thân',
      birthYear: birthYear,
    );

    int ret = 0;
    try {
      ret = await MemberRepository.addWithProfile(
        obj,
        profile.id,
        profile.name,
        profile.birthYear,
      );
    } catch (ex) {
      debugPrint(ex.toString());
      ret = 0;
    }

    if (!mounted) return;
    if (ret <= 0) {
      setState(() {
        _isLoading = false;
        _error = "Đăng ký thất bại";
      });
      return;
    }

    bool sent = await EmailHelper.sendOtp(
      toEmail: email,
      otp: otp,
      title: 'Xác thực tài khoản',
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (!sent) {
      showMessage(
        context,
        'Đã tạo tài khoản nhưng chưa gửi được email OTP, hãy bấm Gửi lại mã',
      );
    }

    var verified = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => VerifyOtpPage(member: obj)),
    );
    if (!mounted) return;
    if (verified == true) {
      Navigator.pop(context, true);
    } else {
      showMessage(
        context,
        'Tài khoản chưa xác thực, bạn có thể đăng nhập lại để nhận mã OTP',
      );
      Navigator.pop(context, false);
    }
  }
}
