import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../config/app_constants.dart';

/// Circular gradient logo shown at the top of the login screen.
class LoginLogo extends StatelessWidget {
  const LoginLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppConstants.logoSize,
      height: AppConstants.logoSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.accentGradient,
        boxShadow: [
          BoxShadow(
            color: AppColors.accentWithOpacity(0.4),
            blurRadius: AppConstants.blurRadiusXLarge,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Icon(
        Icons.check_circle_rounded,
        color: AppColors.onPrimary,
        size: AppConstants.iconSizeXLarge,
      ),
    );
  }
}
