import 'package:flutter/material.dart';
import '../services/otp_service.dart';
import '../theme/app_theme.dart';
import '../widgets/curved_header.dart';
import 'reset_otp_screen.dart';

// Step 1 of 3: ask for the email.
class ForgotPasswordScreen extends StatefulWidget {
  final String initialEmail;

  const ForgotPasswordScreen({super.key, this.initialEmail = ''});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late final _emailController = TextEditingController(text: widget.initialEmail);
  final OtpService _otpService = OtpService();

  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _sendCode() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showMessage('Enter your email.');
      return;
    }

    setState(() => _isLoading = true);
    final error = await _otpService.sendResetCode(email);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      _showMessage(error);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ResetOtpScreen(email: email)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const CurvedHeader(title: 'Forgot Password'),
          Expanded(
            child: WaveBackground(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.lock_reset_rounded, size: 70, color: AppColors.primary),
                    const SizedBox(height: 16),
                    Text(
                      'Enter your account email. We will send a 6 digit code.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email Address',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton(onPressed: _sendCode, child: const Text('Send Code')),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
