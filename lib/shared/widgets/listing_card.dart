// lib/shared/widgets/listing_card.dart

import 'package:flutter/material.dart';
import '../../core/constant/app_colors.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_theme.dart';
import 'crop_image_widget.dart';
import 'sync_status_badge.dart';

class ListingCard extends StatelessWidget {
  final ListingModel listing;
  final VoidCallback? onTap;
  final bool showSyncStatus;

  const ListingCard({
    super.key,
    required this.listing,
    this.onTap,
    this.showSyncStatus = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: AppTheme.cardShadow,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CropImageWidget(crop: listing.crop, size: 72),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            listing.crop.hausaName,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (showSyncStatus)
                          SyncStatusBadge(
                            status: listing.isSynced == 1 ? 'synced' : 'syncing',
                            showText: false,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${listing.quantityKg.toStringAsFixed(0)} Kg',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.primary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '₦${listing.pricePerKg.toStringAsFixed(0)} / kg',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 16, color: AppColors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            listing.location,
                            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (listing.farmerState.isNotEmpty)
                          Text(
                            listing.farmerState,
                            style: TextStyle(fontSize: 12, color: AppColors.grey, fontWeight: FontWeight.w500),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Icon(Icons.chevron_right, color: AppColors.grey),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
