import 'dart:convert';
import 'package:http/http.dart' as http;

class EmailService {
  static const _serviceId = 'service_4lvjnjp'; // ganti
  static const _templateId = 'template_fmy7xc8'; // ganti
  static const _publicKey = 'v9wx4kTaxqFM9PnBu'; // ganti

  static Future<bool> sendVerificationEmail({
    required String email,
    required String code,
  }) async {
    final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');

    final response = await http.post(
      url,
      headers: {
        'origin': 'http://localhost',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'service_id': _serviceId,
        'template_id': _templateId,
        'user_id': _publicKey,
        'template_params': {
          'user_email': email,
          'verification_code': code,
        },
      }),
    );

    if (response.statusCode == 200) {
      print('✅ Email sent successfully');
      return true;
    } else {
      print('❌ Failed to send email: ${response.body}');
      return false;
    }
  }
}
