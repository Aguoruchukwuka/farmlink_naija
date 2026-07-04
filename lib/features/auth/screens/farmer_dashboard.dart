// lib/features/auth/screens/farmer_dashboard.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constant/app_colors.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/listing_provider.dart';
import '../../../core/providers/market_provider.dart';
import '../../../core/providers/messages_provider.dart';
import '../../../shared/utils/nav_utils.dart';
import '../../../shared/widgets/market_price_row.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../../shared/widgets/sync_status_badge.dart';

class FarmerDashboard extends StatefulWidget {
  const FarmerDashboard({super.key});

  @override
  State<FarmerDashboard> createState() => _FarmerDashboardState();
}

class _FarmerDashboardState extends State<FarmerDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = context.read<AuthProvider>();
      final userId = auth.currentUser?.id;
      if (userId != null) {
        await context.read<ListingProvider>().fetchUserListings(userId);
        await context.read<MessagesProvider>().loadThreads(userId);
      }
      await context.read<MarketProvider>().refresh();
    });
  }

  void _go(String route, {bool replace = false}) {
    if (replace) {
      Navigator.pushReplacementNamed(context, route);
    } else {
      Navigator.pushNamed(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth    = context.watch<AuthProvider>();
    final listing = context.watch<ListingProvider>();
    final market  = context.watch<MarketProvider>();
    final msgs    = context.watch<MessagesProvider>();

    final user         = auth.currentUser;
    final userListings = listing.userListings;
    final activeCount  = userListings.where((l) => l.isActive).length;
    final syncPending  = userListings.where((l) => l.isSynced == 0).length;
    final unreadCount  = msgs.unreadCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('FarmLink Naija'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () => Navigator.pushNamed(context, '/messages'),
            tooltip: 'Messages',
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => Navigator.pushNamed(context, '/notifications'),
            tooltip: 'Notifications',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final uid = auth.currentUser?.id;
          if (uid != null) {
            await listing.fetchUserListings(uid);
            await msgs.loadThreads(uid);
          }
          await market.refresh();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting
              Text(
                'Welcome back, ${user?.fullName.split(' ').first ?? ''}! 👋',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(user?.state ?? '',
                  style: TextStyle(color: AppColors.grey)),
              if (syncPending > 0) ...[
                const SizedBox(height: 8),
                SyncStatusBadge(status: 'syncing'),
              ],

              const SizedBox(height: 20),

              // Stats
              Row(children: [
                Expanded(child: StatCard(
                  title: 'Active Listings',
                  value: '$activeCount',
                  icon: Icons.list_alt_rounded,
                  accentColor: AppColors.primary,
                )),
                const SizedBox(width: 12),
                Expanded(child: StatCard(
                  title: 'Total Views',
                  value: '${userListings.fold(0, (s, l) => s + l.views)}',
                  icon: Icons.remove_red_eye_outlined,
                  accentColor: AppColors.info,
                )),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: StatCard(
                  title: 'Interests',
                  value: '${userListings.fold(0, (s, l) => s + l.interests)}',
                  icon: Icons.favorite_border,
                  accentColor: AppColors.error,
                )),
                const SizedBox(width: 12),
                Expanded(child: StatCard(
                  title: 'Unread Msgs',
                  value: '$unreadCount',
                  icon: Icons.chat_bubble_outline,
                  accentColor: AppColors.warning,
                )),
              ]),

              const SizedBox(height: 24),

              // Market prices
              SectionHeader(
                title: 'Market Prices',
                actionText: 'See All →',
                onActionTap: () => Navigator.pushNamed(context, '/market-prices'),
              ),
              const SizedBox(height: 8),
              market.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      children: Crop.values.take(5).map((crop) {
                        final price = market.getPriceForCrop(crop.code);
                        return MarketPriceRow(crop: crop, pricePerKg: price);
                      }).toList(),
                    ),

              const SizedBox(height: 24),

              // Quick action
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/create-listing'),
                  icon: const Icon(Icons.add),
                  label: const Text('Post a New Listing'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavUtils.build(
        context: context,
        role: UserRole.farmer,
        currentIndex: 0,
        unreadCount: unreadCount,
        navigate: _go,
      ),
    );
  }
}
