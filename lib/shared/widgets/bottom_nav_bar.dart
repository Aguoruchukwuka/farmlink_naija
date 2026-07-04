// lib/shared/widgets/bottom_nav_bar.dart

import 'package:flutter/material.dart';
import '../../core/constant/app_colors.dart';
import '../../core/models/models.dart';

/// Role-aware bottom navigation bar.
/// Farmers see: Home, Listings, Prices, Messages, Profile
/// Buyers see:  Browse, Prices, Messages, Alerts, Profile
class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final UserRole role;
  final int unreadCount;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.role,
    this.unreadCount = 0,
  });

  BottomNavigationBarItem _item(IconData icon, String label) =>
      BottomNavigationBarItem(icon: Icon(icon), label: label);

  @override
  Widget build(BuildContext context) {
    final items = role == UserRole.farmer
        ? [
            _item(Icons.home_rounded, 'Home'),
            _item(Icons.list_alt_rounded, 'My Listings'),
            _item(Icons.trending_up, 'Prices'),
            _messagesItem(),
            _item(Icons.person_outline, 'Profile'),
          ]
        : [
            _item(Icons.storefront_outlined, 'Browse'),
            _item(Icons.trending_up, 'Prices'),
            _messagesItem(),
            _item(Icons.notifications_outlined, 'Alerts'),
            _item(Icons.person_outline, 'Profile'),
          ];

    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      selectedFontSize: 12,
      unselectedFontSize: 12,
      items: items,
    );
  }

  BottomNavigationBarItem _messagesItem() {
    if (unreadCount > 0) {
      return BottomNavigationBarItem(
        icon: Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(Icons.chat_bubble_outline),
            Positioned(
              right: -6,
              top: -4,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                child: Text(
                  unreadCount > 99 ? '99+' : unreadCount.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        label: 'Messages',
      );
    }
    return _item(Icons.chat_bubble_outline, 'Messages');
  }
}
