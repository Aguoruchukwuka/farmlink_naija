// lib/features/auth/screens/login_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final phone = _phoneCtrl.text.trim();
    final pass  = _passwordCtrl.text;

    if (phone.isEmpty || pass.isEmpty) {
      _showSnack('Please enter your phone number and password.');
      return;
    }

    final auth = context.read<AuthProvider>();
    final ok = await auth.login(phone, pass);

    if (!mounted) return;
    if (ok) {
      final role = auth.currentUser?.role;
      // If the user never finished profile setup, send them there first.
      Navigator.pushNamedAndRemoveUntil(
        context,
        role == UserRole.farmer ? '/dashboard' : '/browse',
        (_) => false,
      );
    } else {
      _showSnack(auth.errorMessage ?? 'Login failed. Please try again.');
    }
  }

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text('Welcome back',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Login to your FarmLink account.',
                style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 32),
            AppTextField(
              controller: _phoneCtrl,
              label: 'Phone Number',
              hint: 'e.g. 08031234567',
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _passwordCtrl,
              label: 'Password',
              hint: 'Enter your password',
              isPassword: true,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                text: 'Login',
                isLoading: isLoading,
                onPressed: isLoading ? null : _login,
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/register'),
                child: const Text("Don't have an account? Register"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
