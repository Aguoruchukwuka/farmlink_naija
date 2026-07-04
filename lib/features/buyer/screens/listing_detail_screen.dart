// lib/features/buyer/screens/listing_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constant/app_colors.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/listing_provider.dart';
import '../../../core/providers/messages_provider.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/crop_image_widget.dart';
import '../../../shared/widgets/sync_status_badge.dart';

class ListingDetailScreen extends StatefulWidget {
  final String listingId;
  const ListingDetailScreen({super.key, required this.listingId});

  @override
  State<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends State<ListingDetailScreen> {
  ListingModel? _listing;
  bool _loading = true;
  final _messageCtrl = TextEditingController();
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prov = context.read<ListingProvider>();
    final auth = context.read<AuthProvider>();
    final userId = auth.currentUser?.id;

    // Try cache first
    ListingModel? l = await prov.fetchListingById(widget.listingId);
    if (l == null) {
      // Try remote
      await prov.fetchAllListings();
      l = prov.allListings
          .where((x) => x.id == widget.listingId)
          .firstOrNull;
    }

    // Increment views only if the viewer is NOT the owner
    if (l != null && userId != null && userId != l.farmerId) {
      await prov.incrementView(l.id);
      l = l.copyWith(views: l.views + 1);
    }

    if (!mounted) return;
    setState(() {
      _listing = l;
      _loading = false;
    });
  }

  Future<void> _contactFarmer() async {
    final listing = _listing;
    if (listing == null) return;
    final auth = context.read<AuthProvider>();
    final me = auth.currentUser;
    if (me == null) return;

    // If the current user owns this listing, just take them to messages
    if (me.id == listing.farmerId) {
      Navigator.pushNamed(context, '/messages');
      return;
    }

    final initialMessage = _messageCtrl.text.trim().isNotEmpty
        ? _messageCtrl.text.trim()
        : 'Hi ${listing.farmerName}, I am interested in your ${listing.crop.displayName} listing.';

    setState(() => _isSending = true);

    // Send the initial message
    final ok = await context.read<MessagesProvider>().sendMessage(
      senderId: me.id,
      senderName: me.fullName,
      receiverId: listing.farmerId,
      receiverName: listing.farmerName,
      body: initialMessage,
      listingId: listing.id,
      listingCrop: listing.crop.displayName,
    );

    if (!mounted) return;
    setState(() => _isSending = false);

    if (ok) {
      final threadId = MessageModel.buildThreadId(me.id, listing.farmerId, listing.id);
      Navigator.pushNamed(
        context,
        '/chat',
        arguments: {
          'threadId': threadId,
          'otherUserId': listing.farmerId,
          'otherUserName': listing.farmerName,
          'listingId': listing.id,
          'listingCrop': listing.crop.displayName,
        },
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to start conversation.')),
      );
    }
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final me = auth.currentUser;

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Listing')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final listing = _listing;
    if (listing == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Listing')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🔍', style: TextStyle(fontSize: 60)),
                const SizedBox(height: 16),
                const Text(
                  'Listing not found',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'This listing may have been removed by the farmer.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 24),
                AppButton(
                  text: 'Back to Browse',
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                      context, '/browse', (_) => false),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final isOwner = me?.id == listing.farmerId;

    return Scaffold(
      appBar: AppBar(title: const Text('Listing Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Crop banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.getCropBackground(listing.crop.code),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CropImageWidget(crop: listing.crop, size: 96),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          listing.crop.hausaName,
                          style: const TextStyle(
                              fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          listing.crop.displayName,
                          style: TextStyle(
                              fontSize: 14, color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Price + quantity
            Row(
              children: [
                Expanded(
                  child: _InfoTile(
                    label: 'Price per kg',
                    value: '₦${listing.pricePerKg.toStringAsFixed(0)}',
                    icon: Icons.payments_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _InfoTile(
                    label: 'Quantity',
                    value: '${listing.quantityKg.toStringAsFixed(0)} kg',
                    icon: Icons.scale_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _InfoTile(
                    label: 'Total value',
                    value: '₦${listing.totalPrice.toStringAsFixed(0)}',
                    icon: Icons.attach_money,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _InfoTile(
                    label: 'Views',
                    value: '${listing.views}',
                    icon: Icons.visibility_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Farmer card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.veryLightGrey,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primaryBackground,
                    child: Text(
                      listing.farmerName.isNotEmpty
                          ? listing.farmerName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 18),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(listing.farmerName,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(Icons.location_on,
                                size: 14, color: AppColors.grey),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '${listing.location}${listing.farmerState.isNotEmpty ? ', ${listing.farmerState}' : ''}',
                                style: TextStyle(
                                    fontSize: 13, color: Colors.grey.shade700),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Description
            if (listing.description != null &&
                listing.description!.isNotEmpty) ...[
              const Text('Description',
                  style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.veryLightGrey),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  listing.description!,
                  style: const TextStyle(fontSize: 14, height: 1.5),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Stats footer
            Row(
              children: [
                if (listing.isSynced == 0 && isOwner)
                  const SyncStatusBadge(status: 'syncing'),
                const Spacer(),
                Text(
                  'Posted ${_formatDate(listing.createdAt)}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // CTA
            if (isOwner) ...[
              // Owner view: show interest count, no contact button
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.favorite, color: AppColors.error),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${listing.interests} buyer(s) have shown interest in this listing.',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppButton(
                text: 'View Messages',
                icon: Icons.chat_bubble_outline,
                onPressed: () => Navigator.pushNamed(context, '/messages'),
              ),
            ] else ...[
              const Text('Send a message to the farmer',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _messageCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText:
                      'Hi ${listing.farmerName}, I am interested in your ${listing.crop.displayName}...',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                text: _isSending ? 'Starting chat…' : 'Contact Farmer',
                icon: Icons.send,
                isLoading: _isSending,
                onPressed: _isSending ? null : _contactFarmer,
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    return '${d.day}/${d.month}/${d.year}';
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _InfoTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.veryLightGrey,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        ],
      ),
    );
  }
}
