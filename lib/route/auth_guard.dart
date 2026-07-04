// lib/route/auth_guard.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/models/models.dart';
import '../core/providers/auth_provider.dart';

/// Wraps any protected route. Redirects to /login if no session exists.
/// If [allowedRoles] is provided, also enforces that the user's role is
/// in the allowed set; otherwise sends them to their own home screen.
class AuthGuard extends StatelessWidget {
  final Widget child;
  final List<UserRole>? allowedRoles;

  const AuthGuard({super.key, required this.child, this.allowedRoles});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.currentUser == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final role = auth.currentUser!.role;
    if (allowedRoles != null && !allowedRoles!.contains(role)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          role == UserRole.farmer ? '/dashboard' : '/browse',
          (_) => false,
        );
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return child;
  }
}
