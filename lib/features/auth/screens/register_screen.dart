// lib/features/auth/screens/register_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constant/app_constant.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl     = TextEditingController();
  final _phoneCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl  = TextEditingController();
  String? _selectedState;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final name  = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final pass  = _passwordCtrl.text;
    final conf  = _confirmCtrl.text;

    if (name.isEmpty || phone.isEmpty || pass.isEmpty) {
      _showSnack('Please fill in all fields.');
      return;
    }
    if (phone.length < 10) {
      _showSnack('Enter a valid phone number.');
      return;
    }
    if (pass.length < 6) {
      _showSnack('Password must be at least 6 characters.');
      return;
    }
    if (pass != conf) {
      _showSnack('Passwords do not match.');
      return;
    }
    if (_selectedState == null) {
      _showSnack('Please select your state.');
      return;
    }

    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      fullName:    name,
      phoneNumber: phone,
      state:       _selectedState!,
      password:    pass,
    );

    if (!mounted) return;
    if (ok) {
      // Skip OTP — go straight to profile setup
      Navigator.pushNamedAndRemoveUntil(context, '/profile-setup', (_) => false);
    } else {
      _showSnack(auth.errorMessage ?? 'Registration failed. Please try again.');
    }
  }

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Join FarmLink Naija',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Create your account to get started.',
                style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 28),
            AppTextField(
              controller: _nameCtrl,
              label: 'Full Name',
              hint: 'e.g. Abubakar Sule',
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _phoneCtrl,
              label: 'Phone Number',
              hint: 'e.g. 08031234567',
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: 'State',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
              value: _selectedState,
              items: AppConstants.nigerianStates
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedState = v),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _passwordCtrl,
              label: 'Password',
              hint: 'At least 6 characters',
              isPassword: true,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _confirmCtrl,
              label: 'Confirm Password',
              hint: 'Re-enter your password',
              isPassword: true,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                text: 'Create Account',
                isLoading: isLoading,
                onPressed: isLoading ? null : _register,
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                child: const Text('Already have an account? Login'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
