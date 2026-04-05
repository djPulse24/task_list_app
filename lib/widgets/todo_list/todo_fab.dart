import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/app_colors.dart';
import '../../config/app_constants.dart';
import '../../config/app_strings.dart';

/// Floating action button for adding a new todo.
class TodoFAB extends StatelessWidget {
  final VoidCallback onPressed;

  const TodoFAB({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: onPressed,
      backgroundColor: AppColors.accent,
      foregroundColor: AppColors.onPrimary,
      icon: const Icon(Icons.add_rounded),
      label: Text(
        AppStrings.addTaskButton,
        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
      ),
      elevation: AppConstants.elevationLarge,
    );
  }
}
