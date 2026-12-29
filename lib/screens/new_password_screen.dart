import 'package:flutter/material.dart';
import '../services/otp_service.dart';
import '../theme/app_theme.dart';
import '../widgets/curved_header.dart';

// Step 3 of 3: set and confirm the new password.
class NewPasswordScreen extends StatefulWidget {
  final String email;
  final String code;

  const NewPasswordScreen({super.key, required this.email, required this.code});

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final OtpService _otpService = OtpService();

  bool _isSaving = false;
  bool _obscure = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    final password = _passwordController.text.trim();
    final confirm = _confirmController.text.trim();

    if (password.length < 6) {
      _showMessage('Password must be at least 6 characters.');
      return;
    }
    if (password != confirm) {
      _showMessage('Passwords do not match.');
      return;
    }

    setState(() => _isSaving = true);
    final error = await _otpService.resetPassword(
      email: widget.email,
      code: widget.code,
      newPassword: password,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (error != null) {
      _showMessage(error);
      return;
    }
    _showMessage('Password changed. Please log in.');
    // Back to the login screen.
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      prefixIcon: const Icon(Icons.lock_outline),
      suffixIcon: IconButton(
        icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const CurvedHeader(title: 'New Password'),
          Expanded(
            child: WaveBackground(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscure,
                      decoration: _decoration('New Password'),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: _confirmController,
                      obscureText: _obscure,
                      decoration: _decoration('Confirm Password'),
                    ),
                    const SizedBox(height: 24),
                    _isSaving
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton(onPressed: _save, child: const Text('Change Password')),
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
