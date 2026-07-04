// shared/widgets/market_price_row.dart

import 'package:flutter/material.dart';
import '../../core/constant/app_colors.dart';
import '../../core/models/models.dart';
import 'crop_image_widget.dart';

class MarketPriceRow extends StatelessWidget {
  final Crop crop;
  final double pricePerKg;
  final String? change; // e.g. "+12%" or "-5%"

  const MarketPriceRow({
    super.key,
    required this.crop,
    required this.pricePerKg,
    this.change,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = change?.startsWith('+') ?? true;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.veryLightGrey),
        ),
      ),
      child: Row(
        children: [
          // Crop Image
          CropImageWidget(
            crop: crop,
            size: 52,
          ),
          const SizedBox(width: 16),

          // Crop Name
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  crop.hausaName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  crop.displayName,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.grey,
                  ),
                ),
              ],
            ),
          ),

          // Price
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "₦${pricePerKg.toStringAsFixed(0)}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                "/kg",
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.grey,
                ),
              ),
            ],
          ),

          const SizedBox(width: 12),

          // Change Indicator
          if (change != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isPositive
                    ? AppColors.success.withOpacity(0.15)
                    : AppColors.error.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                change!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isPositive ? AppColors.success : AppColors.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}