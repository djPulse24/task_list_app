import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../bloc/todo_bloc.dart';
import '../../config/app_colors.dart';
import '../../config/app_constants.dart';
import '../../config/app_strings.dart';
import '../../models/todo_model.dart';

// -----------------------------------------------------------------------------
// Slidable task item
// -----------------------------------------------------------------------------

class TodoItem extends StatelessWidget {
  final Todo todo;
  final void Function(Todo) onDelete;

  const TodoItem({super.key, required this.todo, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.paddingSmall),
      child: Slidable(
        key: ValueKey(todo.id),
        startActionPane: ActionPane(
          motion: const DrawerMotion(),
          extentRatio: 0.20,
          children: [
            SlidableAction(
              onPressed: (_) =>
                  context.read<TodoBloc>().add(ToggleTodoEvent(todo)),
              backgroundColor:
                  todo.completed ? AppColors.warning : AppColors.success,
              foregroundColor: AppColors.onPrimary,
              icon: todo.completed ? Icons.undo_rounded : Icons.check_rounded,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(AppConstants.radiusLarge),
              ),
            ),
          ],
        ),
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          extentRatio: 0.20,
          dismissible: DismissiblePane(
            onDismissed: () => onDelete(todo),
          ),
          children: [
            SlidableAction(
              onPressed: (_) => onDelete(todo),
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.onPrimary,
              icon: Icons.delete_rounded,
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(AppConstants.radiusSmall),
              ),
            ),
          ],
        ),
        child: _TodoCard(todo: todo),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Card shell
// -----------------------------------------------------------------------------

class _TodoCard extends StatelessWidget {
  final Todo todo;

  const _TodoCard({required this.todo});

  @override
  Widget build(BuildContext context) {
    final stripeColor = todo.completed ? AppColors.success : AppColors.warning;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.10),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(
              color: AppColors.neutralWithOpacity(0.10),
              width: 2,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(
                  width: 6,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        stripeColor.withValues(alpha: 0.95),
                        stripeColor.withValues(alpha: 0.55),
                      ],
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.paddingLarge,
                  AppConstants.paddingLarge,
                  AppConstants.paddingLarge,
                  AppConstants.paddingLarge,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CompletionCheckbox(todo: todo),
                    const SizedBox(width: AppConstants.paddingMedium),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _TodoTitle(todo: todo),
                          const SizedBox(height: 8),
                          _TodoBadges(todo: todo),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppConstants.paddingSmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Completion checkbox
// -----------------------------------------------------------------------------

class _CompletionCheckbox extends StatelessWidget {
  final Todo todo;

  const _CompletionCheckbox({required this.todo});

  @override
  Widget build(BuildContext context) {
    final ringColor = todo.completed ? AppColors.success : AppColors.warning;

    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () => context.read<TodoBloc>().add(ToggleTodoEvent(todo)),
      child: AnimatedContainer(
        duration: AppConstants.shortAnimationDuration,
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: todo.completed
              ? AppColors.success.withValues(alpha: 0.16)
              : AppColors.warningLight.withValues(alpha: 0.22),
          border: Border.all(
            color: ringColor.withValues(alpha: 0.60),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.warning.withValues(alpha: 0.18),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: AppConstants.shortAnimationDuration,
            child: todo.completed
                ? const Icon(
              Icons.check_rounded,
              key: ValueKey('checked'),
              color: AppColors.success,
              size: 20,
            )
                : Icon(
              Icons.circle_outlined,
              key: const ValueKey('unchecked'),
              color: AppColors.warning.withValues(alpha: 0.85),
              size: 18,
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Title
// -----------------------------------------------------------------------------

class _TodoTitle extends StatelessWidget {
  final Todo todo;

  const _TodoTitle({required this.todo});

  @override
  Widget build(BuildContext context) {
    return Text(
      todo.title,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.poppins(
        fontSize: AppConstants.fontSizeSubtitle,
        height: 1.25,
        fontWeight: FontWeight.w500,
        color: todo.completed ? AppColors.textTertiary : AppColors.textPrimary,
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Sync badges
// -----------------------------------------------------------------------------

class _TodoBadges extends StatelessWidget {
  final Todo todo;

  const _TodoBadges({required this.todo});

  @override
  Widget build(BuildContext context) {
    if (!todo.isLocalOnly && !todo.isPendingSync) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (todo.isLocalOnly)
          _BadgeChip(
            label: AppStrings.localBadge,
            icon: Icons.phone_iphone_rounded,
            fg: AppColors.warning,
            bg: AppColors.warningLight.withValues(alpha: 0.18),
          ),
        if (todo.isPendingSync)
          _BadgeChip(
            label: AppStrings.pendingSyncBadge,
            icon: Icons.sync_rounded,
            fg: AppColors.accent,
            bg: AppColors.accent.withValues(alpha: 0.14),
          ),
      ],
    );
  }
}

class _BadgeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color fg;
  final Color bg;

  const _BadgeChip({
    required this.label,
    required this.icon,
    required this.fg,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingSmall,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: AppConstants.fontSizeSmall,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
