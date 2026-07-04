// shared/widgets/sync_status_badge.dart

import 'package:flutter/material.dart';
import '../../core/constant/app_colors.dart';
import '../../core/constant/app_strings.dart';

class SyncStatusBadge extends StatelessWidget {
  final String status; // "synced", "syncing", "failed", "offline"
  final bool showText;

  const SyncStatusBadge({
    super.key,
    required this.status,
    this.showText = true,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color iconColor;
    IconData icon;
    String label;

    switch (status.toLowerCase()) {
      case "synced":
      case "success":
        bgColor = AppColors.synced.withOpacity(0.15);
        iconColor = AppColors.synced;
        icon = Icons.check_circle;
        label = AppStrings.synced;
        break;

      case "syncing":
        bgColor = AppColors.syncing.withOpacity(0.15);
        iconColor = AppColors.syncing;
        icon = Icons.sync;
        label = AppStrings.syncing;
        break;

      case "failed":
        bgColor = AppColors.failed.withOpacity(0.15);
        iconColor = AppColors.failed;
        icon = Icons.error_outline;
        label = AppStrings.failed;
        break;

      case "offline":
        bgColor = AppColors.offline.withOpacity(0.15);
        iconColor = AppColors.offline;
        icon = Icons.wifi_off;
        label = AppStrings.offline;
        break;

      default:
        bgColor = AppColors.grey.withOpacity(0.15);
        iconColor = AppColors.grey;
        icon = Icons.sync;
        label = "Unknown";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: iconColor,
          ),
          if (showText) ...[
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: iconColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}