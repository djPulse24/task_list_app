import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../bloc/todo_bloc.dart';
import '../../config/app_colors.dart';
import '../../config/app_constants.dart';
import '../../config/app_strings.dart';
import '../../models/todo_model.dart';
import 'todo_item.dart';

// -----------------------------------------------------------------------------
// Scrollable todo list with pull-to-refresh
// -----------------------------------------------------------------------------

class TodoListView extends StatelessWidget {
  final List<Todo> todos;
  final int? refreshUserId;
  final void Function(Todo) onDeleteTodo;

  const TodoListView({
    super.key,
    required this.todos,
    required this.onDeleteTodo,
    this.refreshUserId,
  });

  @override
  Widget build(BuildContext context) {
    if (todos.isEmpty) return const TodoEmptyState();

    return RefreshIndicator(
      color: AppColors.accent,
      onRefresh: () async {
        context
            .read<TodoBloc>()
            .add(RefreshTodosEvent(userId: refreshUserId));
        await Future.delayed(AppConstants.pullRefreshDelay);
      },
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.paddingLarge,
          AppConstants.paddingSmall,
          AppConstants.paddingLarge,
          100,
        ),
        itemCount: todos.length,
        itemBuilder: (context, i) => TodoItem(
          todo: todos[i],
          onDelete: onDeleteTodo,
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Empty state
// -----------------------------------------------------------------------------

class TodoEmptyState extends StatelessWidget {
  const TodoEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.task_alt,
            size: AppConstants.iconSizeHuge,
            color: AppColors.neutral70,
          ),
          const SizedBox(height: AppConstants.paddingXLarge),
          Text(
            AppStrings.noTasksHere,
            style: GoogleFonts.poppins(
              fontSize: AppConstants.fontSizeHeading,
              color: AppColors.neutral60,
            ),
          ),
          Text(
            AppStrings.tapToAddTask,
            style: GoogleFonts.poppins(
              fontSize: AppConstants.fontSizeMedium,
              color: AppColors.neutral70,
            ),
          ),
        ],
      ),
    );
  }
}
