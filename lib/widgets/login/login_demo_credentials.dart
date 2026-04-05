import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/app_colors.dart';
import '../../config/app_constants.dart';
import '../../config/app_strings.dart';

/// Quick-fill demo credential panel shown below the login form.
class LoginDemoCredentials extends StatelessWidget {
  final void Function(String username, String password) onFill;

  const LoginDemoCredentials({super.key, required this.onFill});

  static const _credentials = [
    ('admin', 'admin123'),
    ('user', 'user123'),
    ('demo', 'demo'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.neutralWithOpacity(0.05),
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.demoCredentialsTitle,
            style: GoogleFonts.poppins(
              fontSize: AppConstants.fontSizeSmall,
              color: AppColors.textHint,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppConstants.paddingSmall),
          for (final (username, password) in _credentials)
            _CredentialRow(
              username: username,
              password: password,
              onTap: () => onFill(username, password),
            ),
        ],
      ),
    );
  }
}

class _CredentialRow extends StatelessWidget {
  final String username;
  final String password;
  final VoidCallback onTap;

  const _CredentialRow({
    required this.username,
    required this.password,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding:
            const EdgeInsets.symmetric(vertical: AppConstants.paddingXSmall),
        child: Row(
          children: [
            const Icon(
              Icons.touch_app,
              size: AppConstants.iconSizeSmall,
              color: AppColors.accent,
            ),
            const SizedBox(width: AppConstants.paddingSmall),
            Text(
              '${AppStrings.usernameLabel}: $username / ${AppStrings.passwordLabel}: $password',
              style: GoogleFonts.firaCode(
                fontSize: AppConstants.fontSizeSmall,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
