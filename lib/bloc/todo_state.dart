part of 'todo_bloc.dart';

abstract class TodoState extends Equatable {
  final bool isOnline;
  const TodoState({this.isOnline = true});

  @override
  List<Object?> get props => [isOnline];
}

class TodoInitial extends TodoState {
  const TodoInitial() : super();
}

class TodoLoading extends TodoState {
  const TodoLoading({super.isOnline});
}

class TodoLoaded extends TodoState {
  final List<Todo> todos;
  final List<Todo> filteredTodos;
  final String searchQuery;
  final bool isSyncing;

  const TodoLoaded({
    required this.todos,
    required this.filteredTodos,
    this.searchQuery = '',
    this.isSyncing = false,
    super.isOnline,
  });

  TodoLoaded copyWith({
    List<Todo>? todos,
    List<Todo>? filteredTodos,
    String? searchQuery,
    bool? isSyncing,
    bool? isOnline,
  }) {
    return TodoLoaded(
      todos: todos ?? this.todos,
      filteredTodos: filteredTodos ?? this.filteredTodos,
      searchQuery: searchQuery ?? this.searchQuery,
      isSyncing: isSyncing ?? this.isSyncing,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  int get completedCount => todos.where((t) => t.completed).length;
  int get pendingCount => todos.where((t) => !t.completed).length;

  @override
  List<Object?> get props => [todos, filteredTodos, searchQuery, isSyncing, isOnline];
}

class TodoError extends TodoState {
  final String message;
  final List<Todo> cachedTodos;

  const TodoError({
    required this.message,
    this.cachedTodos = const [],
    super.isOnline,
  });

  @override
  List<Object?> get props => [message, cachedTodos, isOnline];
}

class TodoOperationFailure extends TodoState {
  final String message;
  final List<Todo> todos;

  const TodoOperationFailure({
    required this.message,
    required this.todos,
    super.isOnline,
  });

  @override
  List<Object?> get props => [message, todos, isOnline];
}
