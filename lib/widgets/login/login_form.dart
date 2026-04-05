import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/app_colors.dart';
import '../../config/app_constants.dart';
import '../../config/app_strings.dart';

// -----------------------------------------------------------------------------
// Login form card
// -----------------------------------------------------------------------------

class LoginForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController usernameCtrl;
  final TextEditingController passwordCtrl;
  final bool obscurePassword;
  final bool isLoading;
  final VoidCallback onToggleObscure;
  final VoidCallback onSubmit;

  const LoginForm({
    super.key,
    required this.formKey,
    required this.usernameCtrl,
    required this.passwordCtrl,
    required this.obscurePassword,
    required this.isLoading,
    required this.onToggleObscure,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingXXLarge),
      decoration: BoxDecoration(
        color: AppColors.neutralWithOpacity(0.05),
        borderRadius: BorderRadius.circular(AppConstants.radiusXLarge),
        border: Border.all(color: AppColors.neutralWithOpacity(0.1)),
      ),
      child: Form(
        key: formKey,
        child: Column(
          children: [
            AuthTextField(
              controller: usernameCtrl,
              label: AppStrings.usernameLabel,
              icon: Icons.person_outline_rounded,
              validator: (v) =>
                  v?.isEmpty == true ? AppStrings.signInHint : null,
            ),
            const SizedBox(height: AppConstants.paddingMedium),
            AuthTextField(
              controller: passwordCtrl,
              label: AppStrings.passwordLabel,
              icon: Icons.lock_outline_rounded,
              obscure: obscurePassword,
              suffixIcon: IconButton(
                icon: Icon(
                  obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.textTertiary,
                ),
                onPressed: onToggleObscure,
              ),
              validator: (v) =>
                  v?.isEmpty == true ? AppStrings.passwordHint : null,
              onSubmitted: (_) => onSubmit(),
            ),
            const SizedBox(height: AppConstants.paddingXXLarge),
            LoginSubmitButton(isLoading: isLoading, onPressed: onSubmit),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Reusable auth text field
// -----------------------------------------------------------------------------

class AuthTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscure;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final void Function(String)? onSubmitted;

  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.obscure = false,
    this.suffixIcon,
    this.validator,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      style: GoogleFonts.poppins(color: AppColors.textHint),
      validator: validator,
      onFieldSubmitted: onSubmitted,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: AppColors.textTertiary),
        prefixIcon: Icon(icon, color: AppColors.textTertiary),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: AppColors.neutralWithOpacity(0.08),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        errorStyle: const TextStyle(color: AppColors.error),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Submit button
// -----------------------------------------------------------------------------

class LoginSubmitButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;

  const LoginSubmitButton({
    super.key,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppConstants.buttonHeightLarge,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          ),
          elevation: 0,
        ),
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: AppColors.onPrimary,
                  strokeWidth: 2,
                ),
              )
            : Text(
                AppStrings.signInButton,
                style: GoogleFonts.poppins(
                  fontSize: AppConstants.fontSizeTitle,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
