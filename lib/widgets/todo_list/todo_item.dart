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
// Slidable todo item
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
          children: [
            SlidableAction(
              onPressed: (_) =>
                  context.read<TodoBloc>().add(ToggleTodoEvent(todo)),
              backgroundColor:
                  todo.completed ? AppColors.warning : AppColors.success,
              foregroundColor: AppColors.onPrimary,
              icon: todo.completed ? Icons.undo_rounded : Icons.check_rounded,
              label: todo.completed
                  ? AppStrings.undoAction
                  : AppStrings.doneAction,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(AppConstants.radiusLarge),
              ),
            ),
          ],
        ),
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          dismissible: DismissiblePane(
            onDismissed: () => onDelete(todo),
          ),
          children: [
            SlidableAction(
              onPressed: (_) => onDelete(todo),
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.onPrimary,
              icon: Icons.delete_rounded,
              label: AppStrings.deleteAction,
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(AppConstants.radiusLarge),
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
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: AppColors.neutral0.withValues(alpha: 0.04),
            blurRadius: AppConstants.blurRadiusMedium,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingLarge,
          vertical: AppConstants.paddingXSmall,
        ),
        leading: _CompletionCheckbox(todo: todo),
        title: _TodoTitle(todo: todo),
        subtitle: _TodoBadges(todo: todo),
        trailing: todo.completed
            ? const Icon(
                Icons.verified_rounded,
                color: AppColors.success,
                size: AppConstants.iconSizeStandard,
              )
            : null,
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
    return GestureDetector(
      onTap: () => context.read<TodoBloc>().add(ToggleTodoEvent(todo)),
      child: AnimatedContainer(
        duration: AppConstants.shortAnimationDuration,
        width: AppConstants.checkboxSize,
        height: AppConstants.checkboxSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: todo.completed ? AppColors.success : Colors.transparent,
          border: Border.all(
            color: todo.completed ? AppColors.success : AppColors.divider,
            width: 2,
          ),
        ),
        child: todo.completed
            ? const Icon(Icons.check, color: AppColors.onPrimary, size: 16)
            : null,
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
      style: GoogleFonts.poppins(
        fontSize: AppConstants.fontSizeSubtitle,
        fontWeight: FontWeight.w500,
        color: todo.completed ? AppColors.textTertiary : AppColors.textPrimary,
        decoration: todo.completed ? TextDecoration.lineThrough : null,
        decorationColor: AppColors.textTertiary,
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

    return Row(
      children: [
        if (todo.isLocalOnly)
          _Badge(
            label: AppStrings.localBadge,
            textColor: AppColors.warning,
            backgroundColor: AppColors.warningLight.withValues(alpha: 0.2),
          ),
        if (todo.isLocalOnly && todo.isPendingSync)
          const SizedBox(width: AppConstants.paddingXSmall),
        if (todo.isPendingSync)
          _Badge(
            label: AppStrings.pendingSyncBadge,
            textColor: AppColors.accent,
            backgroundColor: AppColors.accent.withValues(alpha: 0.2),
          ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color textColor;
  final Color backgroundColor;

  const _Badge({
    required this.label,
    required this.textColor,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: AppConstants.paddingXSmall),
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingXSmall,
        vertical: AppConstants.paddingXSmall,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: AppConstants.fontSizeSmall,
          color: textColor,
        ),
      ),
    );
  }
}
