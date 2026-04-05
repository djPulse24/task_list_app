import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../config/app_strings.dart';
import '../models/todo_model.dart';
import '../repositories/todo_repository.dart';
import '../services/connectivity_service.dart';
import '../services/log_service.dart';

part 'todo_event.dart';
part 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  static const String _tag = AppStrings.tagTodoBloc;

  final TodoRepository _repository;
  final ConnectivityService _connectivityService;
  StreamSubscription<bool>? _connectivitySub;

  TodoBloc({
    required TodoRepository repository,
    required ConnectivityService connectivityService,
  })  : _repository = repository,
        _connectivityService = connectivityService,
        super(const TodoInitial()) {
    on<LoadTodosEvent>(_onLoadTodos);
    on<RefreshTodosEvent>(_onRefreshTodos);
    on<AddTodoEvent>(_onAddTodo);
    on<ToggleTodoEvent>(_onToggleTodo);
    on<DeleteTodoEvent>(_onDeleteTodo);
    on<SearchTodosEvent>(_onSearchTodos);
    on<SyncPendingEvent>(_onSyncPending);
    on<ConnectivityChangedEvent>(_onConnectivityChanged);

    _connectivitySub =
        _connectivityService.onConnectivityChanged.listen((connected) {
          LogService.info(
            '${AppStrings.connectivityChangedEvent}${AppStrings.colonFormat}$connected',
            tag: _tag,
          );
          add(ConnectivityChangedEvent(connected));
        });
  }

  Future<void> _onLoadTodos(
      LoadTodosEvent event, Emitter<TodoState> emit) async {
    final isOnline = await _connectivityService.isConnected;
    LogService.info(
      '${AppStrings.loadingTodos} - ${AppStrings.userId}${AppStrings.colonFormat}${event.userId}, ${AppStrings.onlineLabel}${AppStrings.colonFormat}$isOnline',
      tag: _tag,
    );
    emit(TodoLoading(isOnline: isOnline));
    try {
      final todos = await _repository.getTodos(userId: event.userId);
      emit(TodoLoaded(
        todos: todos,
        filteredTodos: todos,
        isOnline: isOnline,
      ));
      LogService.info(
        '${AppStrings.todosLoadedSuccessfully} - ${AppStrings.count}${AppStrings.colonFormat}${todos.length}',
        tag: _tag,
      );
    } catch (e) {
      final errorMsg = e.toString().replaceAll('${AppStrings.exception}: ', '');
      LogService.error(AppStrings.failedToLoadTodosBloc,
          tag: _tag, exception: e);
      emit(TodoError(
        message: errorMsg,
        isOnline: isOnline,
      ));
    }
  }

  Future<void> _onRefreshTodos(
      RefreshTodosEvent event, Emitter<TodoState> emit) async {
    final currentState = state;
    final isOnline = await _connectivityService.isConnected;
    LogService.info(
      '${AppStrings.refreshingTodos} - ${AppStrings.userId}${AppStrings.colonFormat}${event.userId}',
      tag: _tag,
    );

    try {
      final todos = await _repository.getTodos(userId: event.userId);
      String query = '';
      if (currentState is TodoLoaded) {
        query = currentState.searchQuery;
      }
      final filtered = _filterTodos(todos, query);
      emit(TodoLoaded(
        todos: todos,
        filteredTodos: filtered,
        searchQuery: query,
        isOnline: isOnline,
      ));
      LogService.info(AppStrings.todosRefreshedSuccessfully, tag: _tag);
    } catch (e) {
      if (currentState is TodoLoaded) {
        final errorMsg = e.toString().replaceAll('${AppStrings.exception}: ', '');
        LogService.warning(
            AppStrings.refreshFailedShowingErrorState,
            tag: _tag,
            exception: e);
        emit(TodoOperationFailure(
          message: '${AppStrings.refreshFailedMessage}$errorMsg',
          todos: currentState.todos,
          isOnline: isOnline,
        ));
        await Future.delayed(const Duration(seconds: 3));
        emit(currentState.copyWith(isOnline: isOnline));
      }
    }
  }

  Future<void> _onAddTodo(AddTodoEvent event, Emitter<TodoState> emit) async {
    final currentState = state;
    if (currentState is! TodoLoaded) return;

    LogService.info(AppStrings.addTodoEventTriggered, tag: _tag);

    try {
      final newTodo = await _repository.addTodo(
        title: event.title,
        userId: event.userId,
      );
      final updatedTodos = [newTodo, ...currentState.todos];
      final filtered = _filterTodos(updatedTodos, currentState.searchQuery);
      emit(currentState.copyWith(
        todos: updatedTodos,
        filteredTodos: filtered,
      ));
      LogService.info(
        '${AppStrings.todoAddedSuccessfully} - ${AppStrings.id}${AppStrings.colonFormat}${newTodo.id}',
        tag: _tag,
      );
    } catch (e) {
      final errorMsg = e.toString().replaceAll('${AppStrings.exception}: ', '');
      LogService.error(AppStrings.errorInAddTodo, tag: _tag, exception: e);
      emit(TodoOperationFailure(
        message: '${AppStrings.failedToAddTask}$errorMsg',
        todos: currentState.todos,
        isOnline: currentState.isOnline,
      ));
      await Future.delayed(const Duration(seconds: 3));
      emit(currentState);
    }
  }

  Future<void> _onToggleTodo(
      ToggleTodoEvent event, Emitter<TodoState> emit) async {
    final currentState = state;
    if (currentState is! TodoLoaded) return;

    LogService.info(
      '${AppStrings.togglingTodoBloc} - ${AppStrings.id}${AppStrings.colonFormat}${event.todo.id}',
      tag: _tag,
    );

    final updatedTodos = currentState.todos.map((t) {
      return (event.todo.localUuid != null && t.localUuid != null)
          ? (t.localUuid == event.todo.localUuid
          ? t.copyWith(completed: !t.completed)
          : t)
          : (t.id == event.todo.id
          ? t.copyWith(completed: !t.completed)
          : t);
    }).toList();
    final filtered = _filterTodos(updatedTodos, currentState.searchQuery);
    emit(currentState.copyWith(todos: updatedTodos, filteredTodos: filtered));

    try {
      await _repository.toggleTodo(event.todo);
      LogService.info(
        '${AppStrings.todoToggledSuccessfully} - ${AppStrings.id}${AppStrings.colonFormat}${event.todo.id}',
        tag: _tag,
      );
    } catch (e) {
      LogService.warning(AppStrings.failedToToggleTodoReverting,
          tag: _tag, exception: e);
      final reverted = currentState.todos;
      emit(TodoOperationFailure(
        message: AppStrings.failedToUpdateTaskMessage,
        todos: reverted,
        isOnline: currentState.isOnline,
      ));
      await Future.delayed(const Duration(seconds: 3));
      emit(currentState);
    }
  }

  Future<void> _onDeleteTodo(
      DeleteTodoEvent event, Emitter<TodoState> emit) async {
    final currentState = state;
    if (currentState is! TodoLoaded) return;

    LogService.info(
      '${AppStrings.deletingTodoBloc} - ${AppStrings.id}${AppStrings.colonFormat}${event.todo.id}',
      tag: _tag,
    );

    final updatedTodos = currentState.todos.where((t) {
      if (event.todo.localUuid != null && t.localUuid != null) {
        return t.localUuid != event.todo.localUuid;
      }
      return t.id != event.todo.id;
    }).toList();
    final filtered = _filterTodos(updatedTodos, currentState.searchQuery);
    emit(currentState.copyWith(todos: updatedTodos, filteredTodos: filtered));

    try {
      await _repository.deleteTodo(event.todo);
      LogService.info(
        '${AppStrings.todoDeletedSuccessfully} - ${AppStrings.id}${AppStrings.colonFormat}${event.todo.id}',
        tag: _tag,
      );
    } catch (e) {
      LogService.warning(AppStrings.failedToDeleteTodoReverting,
          tag: _tag, exception: e);
      emit(TodoOperationFailure(
        message: AppStrings.failedToDeleteTaskMessage,
        todos: currentState.todos,
        isOnline: currentState.isOnline,
      ));
      await Future.delayed(const Duration(seconds: 3));
      emit(currentState);
    }
  }

  void _onSearchTodos(SearchTodosEvent event, Emitter<TodoState> emit) {
    final currentState = state;
    if (currentState is! TodoLoaded) return;

    LogService.info(
      '${AppStrings.searchingTodos} - ${AppStrings.query}${AppStrings.colonFormat}${event.query}',
      tag: _tag,
    );
    final filtered = _filterTodos(currentState.todos, event.query);
    emit(currentState.copyWith(
      filteredTodos: filtered,
      searchQuery: event.query,
    ));
  }

  Future<void> _onSyncPending(
      SyncPendingEvent event, Emitter<TodoState> emit) async {
    final currentState = state;
    if (currentState is! TodoLoaded) return;

    LogService.info(AppStrings.syncingPendingOps, tag: _tag);
    emit(currentState.copyWith(isSyncing: true));
    try {
      await _repository.syncPendingOperations();
      final todos = await _repository.getTodos();
      final filtered = _filterTodos(todos, currentState.searchQuery);
      emit(currentState.copyWith(
        todos: todos,
        filteredTodos: filtered,
        isSyncing: false,
      ));
      LogService.info(AppStrings.syncCompletedSuccessfully, tag: _tag);
    } catch (e) {
      LogService.warning(AppStrings.syncFailedBloc, tag: _tag, exception: e);
      emit(currentState.copyWith(isSyncing: false));
    }
  }

  void _onConnectivityChanged(
      ConnectivityChangedEvent event, Emitter<TodoState> emit) {
    final currentState = state;
    if (currentState is TodoLoaded) {
      emit(currentState.copyWith(isOnline: event.isConnected));
      if (event.isConnected) {
        LogService.info(AppStrings.connectedTriggering, tag: _tag);
        add(const SyncPendingEvent());
      }
    }
  }

  List<Todo> _filterTodos(List<Todo> todos, String query) {
    if (query.isEmpty) return todos;
    final lower = query.toLowerCase();
    return todos
        .where((t) => t.title.toLowerCase().contains(lower))
        .toList();
  }

  @override
  Future<void> close() {
    LogService.info(AppStrings.closingTodoBloc, tag: _tag);
    _connectivitySub?.cancel();
    return super.close();
  }
}