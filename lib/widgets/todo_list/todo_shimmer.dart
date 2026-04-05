import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../config/app_colors.dart';
import '../../config/app_constants.dart';

/// Shimmer skeleton shown while todos are loading for the first time.
class TodoShimmerList extends StatelessWidget {
  const TodoShimmerList({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.neutral80,
      highlightColor: AppColors.neutral70,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        itemCount: AppConstants.maxShimmerItems,
        itemBuilder: (_, __) => Container(
          margin: const EdgeInsets.only(bottom: AppConstants.paddingSmall),
          height: AppConstants.listTileHeight,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
          ),
        ),
      ),
    );
  }
}
