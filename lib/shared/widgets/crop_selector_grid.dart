// shared/widgets/crop_selector_grid.dart

import 'package:flutter/material.dart';
import '../../core/constant/app_colors.dart';
import '../../core/models/models.dart';
import 'crop_image_widget.dart';

class CropSelectorGrid extends StatelessWidget {
  final Crop? selectedCrop;
  final Function(Crop) onCropSelected;

  const CropSelectorGrid({
    super.key,
    this.selectedCrop,
    required this.onCropSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.0,
      ),
      itemCount: Crop.values.length,
      itemBuilder: (context, index) {
        final crop = Crop.values[index];
        final isSelected = selectedCrop == crop;

        return GestureDetector(
          onTap: () => onCropSelected(crop),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary
                  : AppColors.getCropBackground(crop.code),
              borderRadius: BorderRadius.circular(16),
              border: isSelected
                  ? Border.all(color: AppColors.primary, width: 3)
                  : null,
              boxShadow: isSelected
                  ? [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CropImageWidget(
                  crop: crop,
                  size: 48,
                  showEmojiFallback: true,
                ),
                const SizedBox(height: 8),
                Text(
                  crop.hausaName,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}