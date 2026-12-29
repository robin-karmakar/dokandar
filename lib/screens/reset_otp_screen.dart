import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/otp_service.dart';
import '../theme/app_theme.dart';
import '../widgets/curved_header.dart';
import 'new_password_screen.dart';

// Step 2 of 3: enter the code from the email.
class ResetOtpScreen extends StatefulWidget {
  final String email;

  const ResetOtpScreen({super.key, required this.email});

  @override
  State<ResetOtpScreen> createState() => _ResetOtpScreenState();
}

class _ResetOtpScreenState extends State<ResetOtpScreen> {
  final _codeController = TextEditingController();
  final OtpService _otpService = OtpService();

  Timer? _timer;
  int _secondsLeft = 0;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  // Matches the 60 second resend cooldown on the server.
  void _startCountdown() {
    _timer?.cancel();
    setState(() => _secondsLeft = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 1) timer.cancel();
      setState(() => _secondsLeft -= 1);
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _resend() async {
    _startCountdown();
    final error = await _otpService.sendResetCode(widget.email);
    if (!mounted) return;
    _codeController.clear();
    _showMessage(error ?? 'A new code has been sent.');
  }

  Future<void> _verify() async {
    final code = _codeController.text.trim();
    if (code.length != 6) {
      _showMessage('Enter the 6 digit code.');
      return;
    }

    setState(() => _isChecking = true);
    final error = await _otpService.checkResetCode(email: widget.email, code: code);
    if (!mounted) return;
    setState(() => _isChecking = false);

    if (error != null) {
      _showMessage(error);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NewPasswordScreen(email: widget.email, code: code)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const CurvedHeader(title: 'Enter Code'),
          Expanded(
            child: WaveBackground(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.mark_email_read_outlined, size: 70, color: AppColors.primary),
                    const SizedBox(height: 16),
                    Text(
                      'A code was sent to:\n${widget.email}',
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
                    _isChecking
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton(onPressed: _verify, child: const Text('Verify Code')),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: _secondsLeft > 0 ? null : _resend,
                      child: Text(_secondsLeft > 0 ? 'Resend code in ${_secondsLeft}s' : 'Resend code'),
                    ),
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
