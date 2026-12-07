import 'package:flutter/material.dart';
import 'package:health_app/email_helper.dart';
import 'package:health_app/health_profile.dart';
import 'package:health_app/health_profile_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/member.dart';
import 'package:health_app/member_repository.dart';
import 'package:health_app/session_helper.dart';

/// Màn hình nhập mã OTP 6 số để xác thực email tài khoản.
class VerifyOtpPage extends StatefulWidget {
  final Member member;
  const VerifyOtpPage({super.key, required this.member});

  @override
  State<StatefulWidget> createState() => _VerifyOtpPageState();
}

class _VerifyOtpPageState extends State<VerifyOtpPage> {
  final _otpController = TextEditingController();
  bool _isSending = false;
  String? _error;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Xác thực Email')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mã xác nhận gồm 6 chữ số đã được gửi tới:',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              widget.member.email,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Nhập mã OTP (6 chữ số)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _isSending ? null : _onVerify,
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Xác nhận'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: _isSending ? null : _onResend,
                  icon: const Icon(Icons.refresh),
                  label: Text(_isSending ? 'Đang gửi...' : 'Gửi lại mã'),
                ),
              ],
            ),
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

  void _onVerify() async {
    String inputOtp = _otpController.text.trim();
    if (inputOtp.length != 6) {
      setState(() => _error = 'Vui lòng nhập đủ 6 chữ số OTP');
      return;
    }

    Member? current = await MemberRepository.getMemberById(widget.member.id);
    if (!mounted) return;
    if (current == null || current.otp != inputOtp) {
      setState(() => _error = 'Mã OTP không chính xác');
      return;
    }

    await MemberRepository.verifyEmail(current.id);
    HealthProfile? profile = await HealthProfileRepository.getFirstByMember(
      current.id,
    );
    if (!mounted) return;
    if (profile != null) {
      await SessionHelper.save(current);
      await SessionHelper.saveProfile(profile);
    }
    if (!mounted) return;
    showMessage(context, 'Xác thực email thành công');
    Navigator.pop(context, true);
  }

  void _onResend() async {
    setState(() {
      _isSending = true;
      _error = null;
    });

    String newOtp = EmailHelper.generateOtp();
    await MemberRepository.updateOtp(widget.member.id, newOtp);
    bool sent = await EmailHelper.sendOtp(
      toEmail: widget.member.email,
      otp: newOtp,
      title: 'Xác thực tài khoản',
    );
    if (!mounted) return;
    setState(() => _isSending = false);

    if (sent) {
      showMessage(context, 'Đã gửi lại mã OTP mới tới email');
    } else {
      setState(
        () =>
            _error = 'Không gửi được email. Kiểm tra kết nối mạng hoặc Gmail.',
      );
    }
  }
}
