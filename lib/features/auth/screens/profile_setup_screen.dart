// lib/features/auth/screens/profile_setup_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../shared/widgets/app_button.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  UserRole _role = UserRole.farmer;
  bool _isSaving = false;

  Future<void> _finish() async {
    setState(() => _isSaving = true);
    final auth = context.read<AuthProvider>();

    if (auth.currentUser == null) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
      return;
    }

    final updated = auth.currentUser!.copyWith(role: _role);
    await auth.updateProfile(updated);

    if (!mounted) return;
    setState(() => _isSaving = false);

    Navigator.pushNamedAndRemoveUntil(
      context,
      _role == UserRole.farmer ? '/dashboard' : '/browse',
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Setup'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text('How will you use FarmLink?',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Choose your role to personalise your experience.',
                style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 36),
            _RoleTile(
              label: 'Farmer 🌾',
              subtitle: 'I want to list and sell my produce.',
              selected: _role == UserRole.farmer,
              onTap: () => setState(() => _role = UserRole.farmer),
            ),
            const SizedBox(height: 16),
            _RoleTile(
              label: 'Buyer 🛒',
              subtitle: 'I want to browse and buy produce.',
              selected: _role == UserRole.buyer,
              onTap: () => setState(() => _role = UserRole.buyer),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                text: 'Save & Continue',
                isLoading: _isSaving,
                onPressed: _isSaving ? null : _finish,
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _RoleTile extends StatelessWidget {
  final String label;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _RoleTile({
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE8F5E9) : Colors.white,
          border: Border.all(
            color: selected ? const Color(0xFF2E7D32) : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: TextStyle(
                          color: Colors.grey.shade600, fontSize: 13)),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 28),
          ],
        ),
      ),
    );
  }
}
