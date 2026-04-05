import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/app_colors.dart';
import '../config/app_constants.dart';
import '../config/app_strings.dart';

class TodoStatsCard extends StatelessWidget {
  final int total;
  final int completed;
  final int pending;
  final bool isSyncing;

  const TodoStatsCard({
    super.key,
    required this.total,
    required this.completed,
    required this.pending,
    this.isSyncing = false,
  });

  double get _progress => total == 0 ? 0.0 : completed / total;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppConstants.paddingXSmall,
        AppConstants.paddingLarge,
        AppConstants.paddingXSmall,
        AppConstants.paddingLarge,
      ),
      padding: const EdgeInsets.all(AppConstants.paddingXLarge),
      decoration: BoxDecoration(
        gradient: AppColors.statsGradient,
        borderRadius: BorderRadius.circular(AppConstants.radiusXLarge),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: AppConstants.blurRadiusLarge,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProgressHeader(progress: _progress, isSyncing: isSyncing),
          const SizedBox(height: AppConstants.paddingMedium),
          _ProgressBar(value: _progress),
          const SizedBox(height: AppConstants.paddingXLarge),
          _StatChipsRow(
            total: total,
            completed: completed,
            pending: pending,
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Progress header row
// -----------------------------------------------------------------------------

class _ProgressHeader extends StatelessWidget {
  final double progress;
  final bool isSyncing;

  const _ProgressHeader({required this.progress, required this.isSyncing});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          AppStrings.progressLabel,
          style: GoogleFonts.poppins(
            color: AppColors.textHint,
            fontSize: AppConstants.fontSizeBody,
          ),
        ),
        if (isSyncing) const _SyncingIndicator(),
        Text(
          '${(progress * 100).toStringAsFixed(0)}${AppStrings.percentFormat}',
          style: GoogleFonts.poppins(
            color: AppColors.onPrimary,
            fontSize: AppConstants.fontSizeBody,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SyncingIndicator extends StatelessWidget {
  const _SyncingIndicator();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(
          width: 12,
          height: 12,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(width: AppConstants.paddingSmall),
        Text(
          AppStrings.syncingLabel,
          style: GoogleFonts.poppins(
            color: AppColors.accent,
            fontSize: AppConstants.fontSizeSmall,
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Progress bar
// -----------------------------------------------------------------------------

class _ProgressBar extends StatelessWidget {
  final double value;

  const _ProgressBar({required this.value});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
      child: LinearProgressIndicator(
        value: value,
        backgroundColor: AppColors.neutralWithOpacity(0.1),
        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
        minHeight: AppConstants.progressBarHeight,
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Stat chips
// -----------------------------------------------------------------------------

class _StatChipsRow extends StatelessWidget {
  final int total;
  final int completed;
  final int pending;

  const _StatChipsRow({
    required this.total,
    required this.completed,
    required this.pending,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatChip(
          label: AppStrings.totalLabel,
          count: total,
          icon: Icons.list_rounded,
          color: AppColors.textHint,
        ),
        const SizedBox(width: AppConstants.paddingMedium),
        _StatChip(
          label: AppStrings.doneLabel,
          count: completed,
          icon: Icons.check_circle_rounded,
          color: AppColors.success,
        ),
        const SizedBox(width: AppConstants.paddingMedium),
        _StatChip(
          label: AppStrings.pendingLabel,
          count: pending,
          icon: Icons.radio_button_unchecked_rounded,
          color: AppColors.warning,
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int count;
  final IconData icon;
  final Color color;

  const _StatChip({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppConstants.paddingMedium,
          horizontal: AppConstants.paddingMedium,
        ),
        decoration: BoxDecoration(
          color: AppColors.neutralWithOpacity(0.06),
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: AppConstants.iconSizeStandard),
            const SizedBox(width: AppConstants.paddingSmall),
            Flexible(child: _StatChipText(label: label, count: count)),
          ],
        ),
      ),
    );
  }
}

class _StatChipText extends StatelessWidget {
  final String label;
  final int count;

  const _StatChipText({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          count.toString(),
          style: GoogleFonts.poppins(
            color: AppColors.onPrimary,
            fontSize: AppConstants.fontSizeTitle,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            color: AppColors.textTertiary,
            fontSize: AppConstants.fontSizeSmall,
          ),
        ),
      ],
    );
  }
}
