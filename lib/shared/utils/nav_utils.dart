// lib/shared/utils/nav_utils.dart

import 'package:flutter/widgets.dart';
import '../../core/models/models.dart';
import '../widgets/bottom_nav_bar.dart';

/// Builds a role-aware BottomNavBar and routes each tap to the correct
/// screen depending on whether the user is a Farmer or Buyer.
class NavUtils {
  static BottomNavBar build({
    required BuildContext context,
    required UserRole role,
    required int currentIndex,
    required int unreadCount,
    required void Function(String route, {bool replace}) navigate,
  }) {
    return BottomNavBar(
      role: role,
      currentIndex: currentIndex,
      unreadCount: unreadCount,
      onTap: (i) {
        // Index mapping per role:
        // Farmer:  0=Home, 1=My Listings, 2=Prices, 3=Messages, 4=Profile
        // Buyer:   0=Browse, 1=Prices,     2=Messages, 3=Alerts, 4=Profile
        if (role == UserRole.farmer) {
          switch (i) {
            case 0: navigate('/dashboard', replace: true); break;
            case 1: navigate('/my-listings', replace: true); break;
            case 2: navigate('/market-prices', replace: false); break;
            case 3: navigate('/messages', replace: false); break;
            case 4: navigate('/profile', replace: false); break;
          }
        } else {
          switch (i) {
            case 0: navigate('/browse', replace: true); break;
            case 1: navigate('/market-prices', replace: false); break;
            case 2: navigate('/messages', replace: false); break;
            case 3: navigate('/notifications', replace: false); break;
            case 4: navigate('/profile', replace: false); break;
          }
        }
      },
    );
  }
}
