// lib/features/auth/screens/my_listings_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/listing_provider.dart';
import '../../../core/providers/messages_provider.dart';
import '../../../shared/utils/nav_utils.dart';
import '../../../shared/widgets/listing_card.dart';
import '../../../shared/widgets/empty_state.dart';

class MyListingsScreen extends StatefulWidget {
  const MyListingsScreen({super.key});

  @override
  State<MyListingsScreen> createState() => _MyListingsScreenState();
}

class _MyListingsScreenState extends State<MyListingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().currentUser?.id;
      if (userId != null) {
        context.read<ListingProvider>().fetchUserListings(userId);
        context.read<MessagesProvider>().refreshUnreadCount(userId);
      }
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
    final provider = context.watch<ListingProvider>();
    final auth = context.watch<AuthProvider>();
    final msgs = context.watch<MessagesProvider>();
    final listings = provider.userListings;

    return Scaffold(
      appBar: AppBar(title: const Text('My Listings')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/create-listing'),
        icon: const Icon(Icons.add),
        label: const Text('Add Listing'),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : listings.isEmpty
              ? const EmptyState(
                  message: 'You have no listings yet.\nTap the button below to post your first one.',
                  iconEmoji: '🌾',
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    final userId = auth.currentUser?.id;
                    if (userId != null) {
                      await context.read<ListingProvider>().fetchUserListings(userId);
                    }
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: listings.length,
                    itemBuilder: (context, i) => ListingCard(
                      listing: listings[i],
                      showSyncStatus: true,
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/listing-detail',
                        arguments: listings[i].id,
                      ),
                    ),
                  ),
                ),
      bottomNavigationBar: NavUtils.build(
        context: context,
        role: UserRole.farmer,
        currentIndex: 1,
        unreadCount: msgs.unreadCount,
        navigate: _go,
      ),
    );
  }
}
