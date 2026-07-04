// lib/shared/widgets/crop_image_widget.dart

import 'package:flutter/material.dart';
import '../../core/models/models.dart';
import '../../core/constant/app_colors.dart';

class CropImageWidget extends StatelessWidget {
  final Crop crop;
  final double size;
  final bool showEmojiFallback;

  const CropImageWidget({
    super.key,
    required this.crop,
    this.size = 48,
    this.showEmojiFallback = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.getCropBackground(crop.code),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          'assets/images/${crop.imageFileName}',
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Center(
            child: Text(crop.emoji, style: TextStyle(fontSize: size * 0.62)),
          ),
        ),
      ),
    );
  }
}

/// Accepts a raw crop-code string — useful when data comes from SQLite.
class CropImageByCode extends StatelessWidget {
  final String cropCode;
  final double size;

  const CropImageByCode({super.key, required this.cropCode, this.size = 48});

  @override
  Widget build(BuildContext context) {
    try {
      final crop = Crop.values.byName(cropCode.toLowerCase());
      return CropImageWidget(crop: crop, size: size);
    } catch (_) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.primaryBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(child: Text('🌾', style: TextStyle(fontSize: size * 0.62))),
      );
    }
  }
}
