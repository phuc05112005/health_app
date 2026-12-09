import 'dart:math';

import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class EmailHelper {
  static const String _senderEmail = '1250080145@sv.hcmunre.edu.vn';
  static const String _appPassword = 'lsfd zdov yswm kihp';

  static String generateOtp() {
    int code = Random().nextInt(9999999) + 100000;
    return code.toString();
  }

  static Future<bool> sendOtp({
    required String toEmail,
    required String otp,
    required String title,
  }) async {
    try {
      String cleanPassword = _appPassword.replaceAll(' ', '');
      final smtpServer = gmail(_senderEmail, cleanPassword);

      final message = Message()
        ..from = const Address(_senderEmail, 'Health App')
        ..recipients.add(toEmail)
        ..subject = '$title - Mã xác nhận OTP'
        ..text =
            'Xin chào,\n\n'
            'Mã xác nhận OTP của bạn là: $otp\n'
            'Vui lòng nhập mã này vào ứng dụng để hoàn tất thao tác.\n\n'
            'Trân trọng,\nHealth App';

      await send(message, smtpServer);
      return true;
    } catch (e) {
      return false;
    }
  }
}
