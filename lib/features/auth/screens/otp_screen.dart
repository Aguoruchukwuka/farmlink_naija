// lib/features/auth/screens/otp_screen.dart
// Note: OTP is not used in the current offline-first flow.
// This screen is kept for future backend integration.

import 'package:flutter/material.dart';
import '../../../shared/widgets/app_button.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify Phone')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.phone_android, size: 64, color: Colors.green),
            const SizedBox(height: 24),
            const Text('Phone Verification',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              'OTP verification will be enabled once the backend is connected.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                text: 'Continue to Profile Setup',
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context, '/profile-setup', (_) => false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
