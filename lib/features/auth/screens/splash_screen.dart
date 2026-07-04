// lib/features/auth/screens/splash_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../shared/widgets/app_button.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Auto-route only when a verified session is already present.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = context.read<AuthProvider>();
      // Give loadCurrentUser (kicked off in main.dart) a moment to settle.
      for (int i = 0; i < 10 && auth.currentUser == null && auth.isLoading; i++) {
        await Future.delayed(const Duration(milliseconds: 50));
      }
      if (!mounted) return;
      final user = auth.currentUser;
      if (user != null) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          user.role == UserRole.farmer ? '/dashboard' : '/browse',
          (_) => false,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isLoggedIn = auth.isLoggedIn;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A3A1A), Color(0xFF4A7C4A)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                const Text('🌾', style: TextStyle(fontSize: 80)),
                const SizedBox(height: 24),
                const Text(
                  'FarmLink Naija',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Linking Farmers. Connecting Markets.',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                if (isLoggedIn)
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      text: 'Continue',
                      onPressed: () {
                        final role = auth.currentUser?.role;
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          role == UserRole.farmer ? '/dashboard' : '/browse',
                          (_) => false,
                        );
                      },
                    ),
                  )
                else ...[
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      text: 'Get Started',
                      onPressed: () => Navigator.pushNamed(context, '/register'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      text: 'Login',
                      isOutlined: true,
                      onPressed: () => Navigator.pushNamed(context, '/login'),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
