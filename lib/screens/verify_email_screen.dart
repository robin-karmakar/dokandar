import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/otp_service.dart';
import '../theme/app_theme.dart';
import '../widgets/curved_header.dart';
import 'auth_gate.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final _codeController = TextEditingController();
  final OtpService _otpService = OtpService();

  bool _isVerifying = false;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _sendCode());
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _sendCode() async {
    setState(() => _isSending = true);
    final error = await _otpService.sendVerificationCode();
    if (!mounted) return;
    setState(() => _isSending = false);
    _showMessage(error ?? 'Code sent. Check your inbox and spam folder.');
  }

  Future<void> _verify() async {
    final code = _codeController.text.trim();
    if (code.length != 6) {
      _showMessage('Enter the 6 digit code.');
      return;
    }

    setState(() => _isVerifying = true);
    final error = await _otpService.verifyEmail(code);
    if (!mounted) return;

    if (error != null) {
      setState(() => _isVerifying = false);
      _showMessage(error);
      return;
    }

    try {
      // Refresh the local user so the app sees the verified flag.
      await FirebaseAuth.instance.currentUser?.reload();
      await FirebaseAuth.instance.currentUser?.getIdToken(true);
    } catch (_) {}

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthGate()),
      (route) => false,
    );
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthGate()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const CurvedHeader(title: 'Verify Email'),
          Expanded(
            child: WaveBackground(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.mark_email_unread_outlined, size: 70, color: AppColors.primary),
                    const SizedBox(height: 20),
                    const Text(
                      'Enter the verification code',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'We send a 6 digit code to:\n$email',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _codeController,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 6,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: const TextStyle(fontSize: 26, letterSpacing: 10, fontWeight: FontWeight.w800),
                      decoration: const InputDecoration(counterText: '', hintText: '------'),
                    ),
                    const SizedBox(height: 20),
                    _isVerifying
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton(onPressed: _verify, child: const Text('Verify')),
                    const SizedBox(height: 10),
                    _isSending
                        ? const Center(child: CircularProgressIndicator())
                        : TextButton(onPressed: _sendCode, child: const Text('Resend code')),
                    // Way out for someone who signed up with a wrong email.
                    TextButton(onPressed: _logout, child: const Text('Use a different account')),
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
