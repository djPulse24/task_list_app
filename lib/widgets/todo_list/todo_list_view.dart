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
// Scrollable task list with pull-to-refresh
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
      backgroundColor: AppColors.surface,
      strokeWidth: 2,
      onRefresh: () async {
        context
            .read<TodoBloc>()
            .add(RefreshTodosEvent(userId: refreshUserId));
        await Future.delayed(AppConstants.pullRefreshDelay);
      },
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        itemCount: todos.length,
        itemBuilder: (context, i) => _AnimatedTodoItem(
          index: i,
          child: TodoItem(
            todo: todos[i],
            onDelete: onDeleteTodo,
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Staggered animation wrapper for list items
// -----------------------------------------------------------------------------

class _AnimatedTodoItem extends StatefulWidget {
  final int index;
  final Widget child;

  const _AnimatedTodoItem({required this.index, required this.child});

  @override
  State<_AnimatedTodoItem> createState() => _AnimatedTodoItemState();
}

class _AnimatedTodoItemState extends State<_AnimatedTodoItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    Future.delayed(Duration(milliseconds: widget.index * 40), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Illustrated icon cluster
            SizedBox(
              width: 120,
              height: 120,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Outer ring
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.accent.withValues(alpha: 0.06),
                    ),
                  ),
                  // Inner ring
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.accent.withValues(alpha: 0.1),
                    ),
                  ),
                  // Icon
                  Icon(
                    Icons.checklist_rounded,
                    size: 44,
                    color: AppColors.accent.withValues(alpha: 0.6),
                  ),
                  // Floating sparkle dots
                  Positioned(
                    top: 14,
                    right: 18,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.accent.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 20,
                    left: 16,
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.success.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text(
              AppStrings.noTasksHere,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.tapToAddTask,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
