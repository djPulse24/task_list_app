import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../bloc/todo_bloc.dart';
import '../../config/app_colors.dart';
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
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
          child: TodoStatsCard(
            total: state.todos.length,
            completed: state.completedCount,
            pending: state.pendingCount,
            isSyncing: state.isSyncing,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
          child: TodoFilterTabs(
            controller: tabController,
            allCount: state.todos.length,
            pendingCount: state.pendingCount,
            doneCount: state.completedCount,
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: tabController,
            physics: const BouncingScrollPhysics(),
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
// Filter tab bar — pill-style floating tabs
// -----------------------------------------------------------------------------

class TodoFilterTabs extends StatelessWidget {
  final TabController controller;
  final int allCount;
  final int pendingCount;
  final int doneCount;

  const TodoFilterTabs({
    super.key,
    required this.controller,
    required this.allCount,
    required this.pendingCount,
    required this.doneCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(4),
      child: TabBar(
        controller: controller,
        indicator: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withValues(alpha: 0.35),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle: GoogleFonts.inter(
          fontWeight: FontWeight.w600,
          fontSize: 13,
          letterSpacing: 0.1,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontWeight: FontWeight.w500,
          fontSize: 13,
        ),
        tabs: [
          _CountTab(label: AppStrings.tabAll, count: allCount),
          _CountTab(label: AppStrings.tabPending, count: pendingCount),
          _CountTab(label: AppStrings.tabDone, count: doneCount),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Tab with optional count badge
// -----------------------------------------------------------------------------

class _CountTab extends StatelessWidget {
  final String label;
  final int count;

  const _CountTab({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Tab(
      height: 36,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
        ],
      ),
    );
  }
}
