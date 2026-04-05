part of 'todo_bloc.dart';

abstract class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object?> get props => [];
}

class LoadTodosEvent extends TodoEvent {
  final int? userId;
  const LoadTodosEvent({this.userId});

  @override
  List<Object?> get props => [userId];
}

class RefreshTodosEvent extends TodoEvent {
  final int? userId;
  const RefreshTodosEvent({this.userId});

  @override
  List<Object?> get props => [userId];
}

class AddTodoEvent extends TodoEvent {
  final String title;
  final int userId;

  const AddTodoEvent({required this.title, required this.userId});

  @override
  List<Object?> get props => [title, userId];
}

class ToggleTodoEvent extends TodoEvent {
  final Todo todo;

  const ToggleTodoEvent(this.todo);

  @override
  List<Object?> get props => [todo];
}

class DeleteTodoEvent extends TodoEvent {
  final Todo todo;

  const DeleteTodoEvent(this.todo);

  @override
  List<Object?> get props => [todo];
}

class SearchTodosEvent extends TodoEvent {
  final String query;

  const SearchTodosEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class SyncPendingEvent extends TodoEvent {
  const SyncPendingEvent();
}

class ConnectivityChangedEvent extends TodoEvent {
  final bool isConnected;

  const ConnectivityChangedEvent(this.isConnected);

  @override
  List<Object?> get props => [isConnected];
}
