import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../bloc/todo_bloc.dart';
import '../config/app_colors.dart';
import '../config/app_constants.dart';
import '../config/app_strings.dart';

class AddTodoDialog extends StatefulWidget {
  final int userId;

  const AddTodoDialog({super.key, required this.userId});

  @override
  State<AddTodoDialog> createState() => _AddTodoDialogState();
}

class _AddTodoDialogState extends State<AddTodoDialog> {
  final _ctrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<TodoBloc>().add(
            AddTodoEvent(title: _ctrl.text.trim(), userId: widget.userId),
          );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppConstants.paddingXXLarge,
        AppConstants.paddingXXLarge,
        AppConstants.paddingXXLarge,
        AppConstants.paddingXXLarge + keyboardHeight,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.radiusXLarge),
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _DragHandle(),
            const SizedBox(height: AppConstants.paddingXLarge),
            const _DialogHeader(),
            const SizedBox(height: AppConstants.paddingXLarge),
            _TaskInputField(controller: _ctrl, onSubmit: _submit),
            const SizedBox(height: AppConstants.paddingXLarge),
            _DialogActions(onCancel: () => Navigator.of(context).pop(), onSubmit: _submit),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Sub-widgets
// -----------------------------------------------------------------------------

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.divider,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _DialogHeader extends StatelessWidget {
  const _DialogHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.newTaskTitle,
          style: GoogleFonts.poppins(
            fontSize: AppConstants.fontSizeHeading,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        Text(
          AppStrings.newTaskSubtitle,
          style: GoogleFonts.poppins(
            fontSize: AppConstants.fontSizeBody,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _TaskInputField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSubmit;

  const _TaskInputField({required this.controller, required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      autofocus: true,
      maxLines: 3,
      minLines: 1,
      style: GoogleFonts.poppins(
        fontSize: AppConstants.fontSizeSubtitle,
        color: AppColors.primary,
      ),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return AppStrings.taskRequired;
        if (v.trim().length < 3) return AppStrings.taskMinLength;
        return null;
      },
      decoration: InputDecoration(
        hintText: AppStrings.newTaskHint,
        hintStyle: GoogleFonts.poppins(color: AppColors.textTertiary),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
      ),
      onFieldSubmitted: (_) => onSubmit(),
    );
  }
}

class _DialogActions extends StatelessWidget {
  final VoidCallback onCancel;
  final VoidCallback onSubmit;

  const _DialogActions({required this.onCancel, required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: onCancel,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                vertical: AppConstants.paddingMedium,
              ),
              side: const BorderSide(color: AppColors.divider),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
              ),
            ),
            child: Text(
              AppStrings.cancelAction,
              style: GoogleFonts.poppins(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppConstants.paddingMedium),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: onSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              padding: const EdgeInsets.symmetric(
                vertical: AppConstants.paddingMedium,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
              ),
              elevation: 0,
            ),
            child: Text(
              AppStrings.addTaskButton,
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}
