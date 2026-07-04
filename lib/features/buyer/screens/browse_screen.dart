// lib/features/buyer/screens/browse_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constant/app_colors.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/listing_provider.dart';
import '../../../core/providers/messages_provider.dart';
import '../../../shared/utils/nav_utils.dart';
import '../../../shared/widgets/app_search_bar.dart';
import '../../../shared/widgets/browse_listing_card.dart';
import '../../../shared/widgets/empty_state.dart';

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  String _searchQuery = '';
  Crop? _filterCrop;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ListingProvider>().fetchAllListings();
      final userId = context.read<AuthProvider>().currentUser?.id;
      if (userId != null) {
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
    final auth     = context.watch<AuthProvider>();
    final msgs     = context.watch<MessagesProvider>();
    final role     = auth.currentUser?.role ?? UserRole.buyer;
    final listings = provider.allListings.where((l) {
      final matchSearch = _searchQuery.isEmpty ||
          l.crop.displayName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          l.location.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          l.farmerName.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchFilter = _filterCrop == null || l.crop == _filterCrop;
      return matchSearch && matchFilter && l.isActive;
    }).toList();

    // Determine current nav index based on role:
    // Buyer index 0 = Browse; Farmer index 2 = Browse (but farmer uses /browse via "Prices" tab fallback)
    // For simplicity: if role is farmer, treat browse as "extra" (no highlight).
    final navIndex = role == UserRole.buyer ? 0 : -1;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Browse Market'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterSheet,
            tooltip: 'Filter by crop',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: AppSearchBar(
              onChanged: (q) => setState(() => _searchQuery = q),
            ),
          ),
          if (_filterCrop != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Chip(
                    label: Text('${_filterCrop!.emoji} ${_filterCrop!.displayName}'),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () => setState(() => _filterCrop = null),
                    backgroundColor: AppColors.primaryBackground,
                  ),
                ],
              ),
            ),
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : listings.isEmpty
                    ? EmptyState(
                        message: _searchQuery.isEmpty
                            ? 'No listings available yet.'
                            : 'No results for "$_searchQuery".',
                        iconEmoji: '🔍',
                      )
                    : RefreshIndicator(
                        onRefresh: () => context.read<ListingProvider>().fetchAllListings(),
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                          itemCount: listings.length,
                          itemBuilder: (context, i) => BrowseListingCard(
                            listing: listings[i],
                            onTap: () => Navigator.pushNamed(
                              context,
                              '/listing-detail',
                              arguments: listings[i].id,
                            ),
                          ),
                        ),
                      ),
          ),
        ],
      ),
      bottomNavigationBar: NavUtils.build(
        context: context,
        role: role,
        currentIndex: navIndex < 0 ? 0 : navIndex,
        unreadCount: msgs.unreadCount,
        navigate: _go,
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Filter by Crop',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: Crop.values.map((crop) {
                final selected = _filterCrop == crop;
                return GestureDetector(
                  onTap: () {
                    setState(() => _filterCrop = selected ? null : crop);
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : AppColors.veryLightGrey,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${crop.emoji} ${crop.displayName}',
                      style: TextStyle(
                        color: selected ? Colors.white : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
