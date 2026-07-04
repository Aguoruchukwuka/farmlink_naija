// lib/features/buyer/screens/notifications_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constant/app_colors.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/messages_provider.dart';
import '../../../shared/utils/nav_utils.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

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
    final role = auth.currentUser?.role ?? UserRole.buyer;

    // Alerts is index 3 for buyer. Farmer doesn't have an Alerts tab —
    // we still show the bottom nav so they can jump elsewhere.
    final navIndex = role == UserRole.buyer ? 3 : 0;

    return Scaffold(
      appBar: AppBar(title: const Text("Notifications")),
      body: ListView.separated(
        padding: const EdgeInsets.all(16.0),
        itemCount: 3,
        separatorBuilder: (context, index) => const Divider(),
        itemBuilder: (context, index) {
          final items = [
            {
              'title': 'Welcome to FarmLink Naija',
              'body':
                  'Browse fresh produce from farmers across Nigeria and connect directly with sellers.',
            },
            {
              'title': 'New messages',
              'body': msgs.unreadCount > 0
                  ? 'You have ${msgs.unreadCount} unread message(s).'
                  : 'No new messages right now.',
            },
            {
              'title': 'Market prices updated',
              'body': 'Tap the Prices tab to view the latest per-kg rates.',
            },
          ];
          final it = items[index];
          return ListTile(
            leading: const CircleAvatar(
              backgroundColor: AppColors.primaryLight,
              child: Icon(Icons.notifications_active, color: AppColors.primary),
            ),
            title: Text(it['title']!),
            subtitle: Text(it['body']!),
            trailing: const Text("now", style: TextStyle(fontSize: 12, color: Colors.grey)),
          );
        },
      ),
      bottomNavigationBar: NavUtils.build(
        context: context,
        role: role,
        currentIndex: navIndex,
        unreadCount: msgs.unreadCount,
        navigate: (route, {bool replace = false}) =>
            _go(context, route, replace: replace),
      ),
    );
  }
}
