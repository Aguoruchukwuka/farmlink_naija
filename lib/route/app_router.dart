// lib/route/app_router.dart

import 'package:flutter/material.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/otp_screen.dart';
import '../features/auth/screens/profile_setup_screen.dart';
import '../features/auth/screens/farmer_dashboard.dart';
import '../features/auth/screens/my_listings_screen.dart';
import '../features/auth/screens/create_listing_screen.dart';
import '../features/auth/screens/profile_screen.dart';
import '../features/buyer/screens/browse_screen.dart';
import '../features/buyer/screens/market_prices_screen.dart';
import '../features/buyer/screens/notifications_screen.dart';
import '../features/buyer/screens/listing_detail_screen.dart';
import '../features/messages/screens/messages_screen.dart';
import '../features/messages/screens/chat_screen.dart';
import 'auth_guard.dart';

class AppRouter {
  static const String splash         = '/';
  static const String login          = '/login';
  static const String register       = '/register';
  static const String otp            = '/otp';
  static const String profileSetup   = '/profile-setup';
  static const String farmerDashboard = '/dashboard';
  static const String myListings     = '/my-listings';
  static const String createListing  = '/create-listing';
  static const String profile        = '/profile';
  static const String buyerBrowse    = '/browse';
  static const String marketPrices   = '/market-prices';
  static const String notifications  = '/notifications';
  static const String listingDetail  = '/listing-detail';
  static const String messages       = '/messages';
  static const String chat           = '/chat';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case otp:
        return MaterialPageRoute(builder: (_) => const OtpScreen());
      case profileSetup:
        return MaterialPageRoute(builder: (_) => const ProfileSetupScreen());

      // Protected routes
      case farmerDashboard:
        return MaterialPageRoute(
            builder: (_) => const AuthGuard(child: FarmerDashboard()));
      case myListings:
        return MaterialPageRoute(
            builder: (_) => const AuthGuard(child: MyListingsScreen()));
      case createListing:
        return MaterialPageRoute(
            builder: (_) => const AuthGuard(child: CreateListingScreen()));
      case profile:
        return MaterialPageRoute(
            builder: (_) => const AuthGuard(child: ProfileScreen()));
      case buyerBrowse:
        return MaterialPageRoute(
            builder: (_) => const AuthGuard(child: BrowseScreen()));
      case marketPrices:
        return MaterialPageRoute(
            builder: (_) => const AuthGuard(child: MarketPricesScreen()));
      case notifications:
        return MaterialPageRoute(
            builder: (_) => const AuthGuard(child: NotificationsScreen()));
      case listingDetail:
        final listingId = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => AuthGuard(
            child: ListingDetailScreen(listingId: listingId ?? ''),
          ),
        );
      case messages:
        return MaterialPageRoute(
            builder: (_) => const AuthGuard(child: MessagesScreen()));
      case chat:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => AuthGuard(
            child: ChatScreen(
              threadId: args?['threadId'] as String? ?? '',
              otherUserId: args?['otherUserId'] as String? ?? '',
              otherUserName: args?['otherUserName'] as String? ?? '',
              listingId: args?['listingId'] as String?,
              listingCrop: args?['listingCrop'] as String?,
            ),
          ),
        );

      default:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
    }
  }
}
