import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../bloc/todo_bloc.dart';
import '../../config/app_colors.dart';
import '../../config/app_constants.dart';
import '../../config/app_strings.dart';
import '../../models/todo_model.dart';
import '../../models/user_model.dart';
import '../todo_stats_card.dart';
import 'todo_list_view.dart';

// -----------------------------------------------------------------------------
// Full loaded state: stats card + filter tabs + tab views
// -----------------------------------------------------------------------------

class TodoLoadedContent extends StatelessWidget {
  final TodoLoaded state;
  final User? user;
  final TabController tabController;
  final void Function(Todo) onDeleteTodo;

  const TodoLoadedContent({
    super.key,
    required this.state,
    required this.user,
    required this.tabController,
    required this.onDeleteTodo,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TodoStatsCard(
          total: state.todos.length,
          completed: state.completedCount,
          pending: state.pendingCount,
          isSyncing: state.isSyncing,
        ),
        TodoFilterTabs(controller: tabController),
        Expanded(
          child: TabBarView(
            controller: tabController,
            children: [
              TodoListView(
                todos: state.filteredTodos,
                refreshUserId: user?.id,
                onDeleteTodo: onDeleteTodo,
              ),
              TodoListView(
                todos: state.filteredTodos
                    .where((t) => !t.completed)
                    .toList(),
                refreshUserId: user?.id,
                onDeleteTodo: onDeleteTodo,
              ),
              TodoListView(
                todos: state.filteredTodos
                    .where((t) => t.completed)
                    .toList(),
                refreshUserId: user?.id,
                onDeleteTodo: onDeleteTodo,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Filter tab bar (All / Pending / Done)
// -----------------------------------------------------------------------------

class TodoFilterTabs extends StatelessWidget {
  final TabController controller;

  const TodoFilterTabs({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surface,
      child: TabBar(
        controller: controller,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.accent,
        labelStyle: GoogleFonts.poppins(
          fontWeight: FontWeight.w600,
          fontSize: AppConstants.fontSizeBody,
        ),
        tabs: const [
          Tab(text: AppStrings.tabAll),
          Tab(text: AppStrings.tabPending),
          Tab(text: AppStrings.tabDone),
        ],
      ),
    );
  }
}
