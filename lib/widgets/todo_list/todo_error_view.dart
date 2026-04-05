import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../bloc/todo_bloc.dart';
import '../../config/app_colors.dart';
import '../../config/app_constants.dart';
import '../../config/app_strings.dart';

/// Full-screen error view with a retry button.
class TodoErrorView extends StatelessWidget {
  final TodoError state;

  const TodoErrorView({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingHuge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              size: AppConstants.iconSizeHuge,
              color: AppColors.neutral70,
            ),
            const SizedBox(height: AppConstants.paddingXLarge),
            Text(
              AppStrings.connectionError,
              style: GoogleFonts.poppins(
                fontSize: AppConstants.fontSizeHeading,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppConstants.paddingMedium),
            Text(
              state.message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: AppConstants.fontSizeBody,
                color: AppColors.textTertiary,
              ),
            ),
            const SizedBox(height: AppConstants.paddingXXLarge),
            ElevatedButton.icon(
              onPressed: () =>
                  context.read<TodoBloc>().add(const LoadTodosEvent()),
              icon: const Icon(Icons.refresh),
              label: const Text(AppStrings.retryButton),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusMedium),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
