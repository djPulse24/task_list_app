import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/app_colors.dart';
import '../../config/app_constants.dart';
import '../../config/app_strings.dart';

/// App name heading and tagline shown below the logo on the login screen.
class LoginTitle extends StatelessWidget {
  const LoginTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          AppStrings.loginScreenTitle,
          style: GoogleFonts.poppins(
            fontSize: AppConstants.fontSizeLogo,
            fontWeight: FontWeight.bold,
            color: AppColors.onPrimary,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: AppConstants.paddingMedium),
        Text(
          AppStrings.loginScreenSubtitle,
          style: GoogleFonts.poppins(
            fontSize: AppConstants.fontSizeSubtitle,
            color: AppColors.textHint,
          ),
        ),
      ],
    );
  }
}
