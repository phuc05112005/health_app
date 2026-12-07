import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/material.dart';
import 'package:health_app/email_helper.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/member.dart';
import 'package:health_app/member_repository.dart';

/// Quên mật khẩu: gửi mã OTP tới email và đặt lại mật khẩu mới.
class ForgotPasswordPage extends StatefulWidget {
  final String _title;
  const ForgotPasswordPage({super.key, required String title}) : _title = title;

  @override
  State<StatefulWidget> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _otpSent = false;
  bool _isSending = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _emailController,
              enabled: !_otpSent && !_isSending,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email đã đăng ký'),
            ),
            const SizedBox(height: 12),
            if (!_otpSent)
              ElevatedButton.icon(
                onPressed: _isSending ? null : _onSendOtp,
                icon: const Icon(Icons.email),
                label: Text(_isSending ? 'Đang gửi mã...' : 'Gửi mã OTP'),
              )
            else ...[
              TextFormField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(
                  labelText: 'Mã OTP (6 chữ số)',
                ),
              ),
              TextFormField(
                controller: _newPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Mật khẩu mới (ít nhất 6 ký tự)',
                ),
              ),
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Xác nhận mật khẩu mới',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _isSending ? null : _onResetPassword,
                    icon: const Icon(Icons.lock_reset),
                    label: const Text('Đặt lại mật khẩu'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: _isSending ? null : _onSendOtp,
                    child: Text(_isSending ? 'Đang gửi...' : 'Gửi lại mã'),
                  ),
                ],
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _onSendOtp() async {
    String email = _emailController.text.trim().toLowerCase();
    if (!email.contains('@')) {
      setState(() => _error = 'Vui lòng nhập email hợp lệ');
      return;
    }

    Member? member = await MemberRepository.getMemberByEmail(email);
    if (!mounted) return;
    if (member == null) {
      setState(() => _error = 'Email không tồn tại trong hệ thống');
      return;
    }

    setState(() {
      _isSending = true;
      _error = null;
    });

    String otp = EmailHelper.generateOtp();
    await MemberRepository.updateOtp(member.id, otp);
    bool sent = await EmailHelper.sendOtp(
      toEmail: email,
      otp: otp,
      title: 'Đặt lại mật khẩu',
    );
    if (!mounted) return;
    setState(() => _isSending = false);

    if (sent) {
      setState(() => _otpSent = true);
      showMessage(context, 'Đã gửi mã OTP tới email của bạn');
    } else {
      setState(
        () =>
            _error = 'Không gửi được email. Kiểm tra kết nối mạng hoặc Gmail.',
      );
    }
  }

  void _onResetPassword() async {
    String email = _emailController.text.trim().toLowerCase();
    String otp = _otpController.text.trim();
    String newPass = _newPasswordController.text.trim();
    String confirmPass = _confirmPasswordController.text.trim();

    if (otp.length != 6) {
      setState(() => _error = 'Vui lòng nhập đủ 6 chữ số OTP');
      return;
    }
    if (newPass.length < 6) {
      setState(() => _error = 'Mật khẩu mới phải từ 6 ký tự trở lên');
      return;
    }
    if (newPass != confirmPass) {
      setState(() => _error = 'Mật khẩu xác nhận không khớp');
      return;
    }

    Member? member = await MemberRepository.getMemberByEmail(email);
    if (!mounted) return;
    if (member == null || member.otp != otp) {
      setState(() => _error = 'Mã OTP không chính xác');
      return;
    }

    String hashed = BCrypt.hashpw(newPass, BCrypt.gensalt());
    await MemberRepository.resetPassword(member.id, hashed);
    if (!mounted) return;
    showMessage(context, 'Đặt lại mật khẩu thành công, vui lòng đăng nhập');
    Navigator.pop(context);
  }
}
