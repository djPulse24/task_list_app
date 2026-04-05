import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/todo_bloc.dart';
import '../config/app_colors.dart';
import '../config/app_strings.dart';
import '../models/todo_model.dart';
import '../models/user_model.dart';
import '../widgets/add_todo_dialog.dart';
import '../widgets/connectivity_banner.dart';
import '../widgets/todo_list/todo_error_view.dart';
import '../widgets/todo_list/todo_fab.dart';
import '../widgets/todo_list/todo_header.dart';
import '../widgets/todo_list/todo_loaded_content.dart';
import '../widgets/todo_list/todo_shimmer.dart';
import 'login_screen.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen>
    with SingleTickerProviderStateMixin {
  final _searchCtrl = TextEditingController();
  bool _showSearch = false;
  late TabController _tabController;

  User? get _currentUser {
    final state = context.read<AuthBloc>().state;
    return state is AuthAuthenticated ? state.user : null;
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    context.read<TodoBloc>().add(LoadTodosEvent(userId: _currentUser?.id));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _showSearch = !_showSearch;
      if (!_showSearch) {
        _searchCtrl.clear();
        context.read<TodoBloc>().add(const SearchTodosEvent(''));
      }
    });
  }

  void _openAddDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTodoDialog(userId: _currentUser?.id ?? 1),
    );
  }

  void _logout() {
    context.read<AuthBloc>().add(const LogoutEvent());
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _onDeleteTodo(Todo todo) {
    context.read<TodoBloc>().add(DeleteTodoEvent(todo));
    _showDeleteSnackbar(todo);
  }

  void _showDeleteSnackbar(Todo todo) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${AppStrings.deletedMessage}${todo.title}'),
        action: SnackBarAction(
          label: AppStrings.undoAction,
          onPressed: () => context.read<TodoBloc>().add(
                AddTodoEvent(title: todo.title, userId: todo.userId),
              ),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state is AuthAuthenticated
        ? (context.watch<AuthBloc>().state as AuthAuthenticated).user
        : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          TodoHeader(
            user: user,
            showSearch: _showSearch,
            searchCtrl: _searchCtrl,
            onToggleSearch: _toggleSearch,
            onLogout: _logout,
          ),
          const ConnectivityBanner(),
          Expanded(child: _buildBody(user)),
        ],
      ),
      floatingActionButton: TodoFAB(onPressed: _openAddDialog),
    );
  }

  Widget _buildBody(User? user) {
    return BlocConsumer<TodoBloc, TodoState>(
      listener: (context, state) {
        if (state is TodoOperationFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.warning,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) => switch (state) {
        TodoLoading() => const TodoShimmerList(),
        TodoError() => TodoErrorView(state: state),
        TodoLoaded() => TodoLoadedContent(
            state: state,
            user: user,
            tabController: _tabController,
            onDeleteTodo: _onDeleteTodo,
          ),
        TodoOperationFailure() => TodoLoadedContent(
            state: TodoLoaded(
              todos: state.todos,
              filteredTodos: state.todos,
              isOnline: state.isOnline,
            ),
            user: user,
            tabController: _tabController,
            onDeleteTodo: _onDeleteTodo,
          ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
