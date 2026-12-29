import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

// Talks to the OTP server. Every method returns null on success,
// otherwise an error message that can be shown to the user.
class OtpService {
  static const String _baseUrl = 'https://dokandar-otp.vercel.app';

  Future<String?> sendVerificationCode() {
    return _post('send-otp', {'purpose': 'verify'}, signedIn: true);
  }

  Future<String?> verifyEmail(String code) {
    return _post('verify-otp', {'code': code}, signedIn: true);
  }

  Future<String?> sendResetCode(String email) {
    return _post('send-otp', {'purpose': 'reset', 'email': email});
  }

  // Validates the code without using it up.
  Future<String?> checkResetCode({required String email, required String code}) {
    return _post('reset-password', {'email': email, 'code': code, 'checkOnly': true});
  }

  Future<String?> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) {
    return _post('reset-password', {
      'email': email,
      'code': code,
      'newPassword': newPassword,
    });
  }

  Future<String?> _post(String path, Map<String, Object> body, {bool signedIn = false}) async {
    try {
      final headers = {'Content-Type': 'application/json'};
      if (signedIn) {
        final token = await FirebaseAuth.instance.currentUser?.getIdToken();
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http
          .post(Uri.parse('$_baseUrl/api/$path'), headers: headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 25));

      if (response.statusCode == 200) return null;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final retryAfter = data['retryAfter'];
      if (retryAfter != null) {
        return 'Please wait $retryAfter seconds before asking for a new code.';
      }
      return data['error'] as String? ?? 'Something went wrong.';
    } catch (_) {
      return 'Could not reach the server. Check your internet and try again.';
    }
  }
}
