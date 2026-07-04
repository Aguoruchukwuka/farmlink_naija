// lib/features/auth/screens/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constant/app_colors.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/messages_provider.dart';
import '../../../shared/utils/nav_utils.dart';
import '../../../shared/widgets/app_button.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _go(BuildContext context, String route, {bool replace = false}) {
    if (replace) {
      Navigator.pushReplacementNamed(context, route);
    } else {
      Navigator.pushNamed(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final msgs = context.watch<MessagesProvider>();
    final user = auth.currentUser;
    final role = user?.role ?? UserRole.farmer;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 16),
            CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.primaryBackground,
              child: Text(
                user?.fullName.isNotEmpty == true
                    ? user!.fullName[0].toUpperCase()
                    : '?',
                style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              user?.fullName ?? '—',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(user?.phoneNumber ?? '—',
                style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 8),
            Chip(
              label: Text(user?.role.displayName ?? '—'),
              backgroundColor: AppColors.primaryBackground,
              labelStyle: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            if (user?.state.isNotEmpty == true)
              Text(user!.state,
                  style: TextStyle(color: Colors.grey.shade500)),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                text: 'Logout',
                isOutlined: true,
                onPressed: () async {
                  await auth.logout();
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
                  }
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      bottomNavigationBar: NavUtils.build(
        context: context,
        role: role,
        currentIndex: 4,
        unreadCount: msgs.unreadCount,
        navigate: (route, {bool replace = false}) => _go(context, route, replace: replace),
      ),
    );
  }
}
