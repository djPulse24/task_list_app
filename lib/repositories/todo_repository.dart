import '../config/app_strings.dart';
import '../models/todo_model.dart';
import '../services/api_service.dart';
import '../services/cache_service.dart';
import '../services/connectivity_service.dart';
import '../services/log_service.dart';

class TodoRepository {
  static const String _tag = AppStrings.tagTodoRepository;

  final TodoApiService _apiService;
  final LocalCacheService _cacheService;
  final ConnectivityService _connectivityService;

  TodoRepository({
    required TodoApiService apiService,
    required LocalCacheService cacheService,
    required ConnectivityService connectivityService,
  })  : _apiService = apiService,
        _cacheService = cacheService,
        _connectivityService = connectivityService;

  Future<List<Todo>> getTodos({
    int? userId,
    int page = 1,
    int pageSize = 20,
  }) async {
    final connected = await _connectivityService.isConnected;

    LogService.info(
      '${AppStrings.gettingTodos} - ${AppStrings.onlineLabel}${AppStrings.colonFormat}$connected',
      tag: _tag,
    );

    if (connected) {
      try {
        final apiTodos = await _apiService.getTodos(
          userId: userId,
          page: page,
          pageSize: pageSize,
        );

        await _cacheService.saveTodos(apiTodos);

        final cachedTodos = _cacheService.getCachedTodos();
        final localOnly = cachedTodos.where((t) => t.isLocalOnly).toList();

        final combinedTodos = [...cachedTodos, ...localOnly];

        LogService.info(
          '${AppStrings.successfullyFetchedTodosRepo}${AppStrings.colonFormat}${combinedTodos.length}',
          tag: _tag,
        );

        return combinedTodos;
      } catch (e) {
        LogService.warning(
          AppStrings.apiCallFailedFallingBack,
          tag: _tag,
        );

        if (_cacheService.hasCachedData) {
          return _cacheService.getCachedTodos();
        }
        rethrow;
      }
    } else {
      LogService.info(
        AppStrings.offlineReturningCached,
        tag: _tag,
      );
      return _cacheService.getCachedTodos();
    }
  }

  Future<Todo> addTodo({
    required String title,
    required int userId,
  }) async {
    final connected = await _connectivityService.isConnected;

    LogService.info(
      '${AppStrings.addingTodo} - ${AppStrings.titleKey}${AppStrings.colonFormat}$title',
      tag: _tag,
    );

    final optimisticTodo = Todo.local(title: title, userId: userId);
    await _cacheService.saveTodo(optimisticTodo);

    if (connected) {
      try {
        final serverTodo = await _apiService.createTodo(
          title: title,
          userId: userId,
        );

        await _cacheService.deleteTodoLocal(0, uuid: optimisticTodo.localUuid);
        await _cacheService.saveTodo(serverTodo);

        LogService.info(
          '${AppStrings.todoCreatedOnServerRepo} - ${AppStrings.id}${AppStrings.colonFormat}${serverTodo.id}',
          tag: _tag,
        );

        return serverTodo;
      } catch (e) {
        LogService.warning(
          AppStrings.failedToCreateOnServerQueuing,
          tag: _tag,
        );

        await _cacheService.addPendingOperation({
          'type': 'create',
          'uuid': optimisticTodo.localUuid,
          'title': title,
          'userId': userId,
        });

        return optimisticTodo;
      }
    }

    await _cacheService.addPendingOperation({
      'type': 'create',
      'uuid': optimisticTodo.localUuid,
      'title': title,
      'userId': userId,
    });

    LogService.info(
      AppStrings.todoAddedLocallyRepo,
      tag: _tag,
    );

    return optimisticTodo;
  }

  Future<Todo> toggleTodo(Todo todo) async {
    final updated = todo.copyWith(completed: !todo.completed);

    await _cacheService.saveTodo(updated);

    LogService.debug(
      '${AppStrings.optimisticUpdateCache} - ${AppStrings.id}${AppStrings.colonFormat}${todo.id}',
      tag: _tag,
    );

    final connected = await _connectivityService.isConnected;

    if (todo.id > 200) {
      LogService.info(
        '${AppStrings.todoUpdatedLocallyOnly} - ${AppStrings.id}${AppStrings.colonFormat}${todo.id}',
        tag: _tag,
      );
      return updated;
    }

    if (connected && !todo.isLocalOnly) {
      try {
        final serverTodo = await _apiService.updateTodo(updated);
        await _cacheService.saveTodo(serverTodo);

        LogService.info(
          AppStrings.todoToggledOnServerRepo,
          tag: _tag,
        );

        return serverTodo;
      } catch (e) {
        LogService.warning(
          AppStrings.failedToToggleOnServerReverting,
          tag: _tag,
          exception: e,
        );
        return updated;
      }
    }

    if (!connected && !todo.isLocalOnly) {
      await _cacheService.addPendingOperation({
        'type': 'update',
        'id': todo.id,
        'uuid': todo.localUuid,
        'completed': updated.completed,
      });

      LogService.info(
        AppStrings.todoToggleQueued,
        tag: _tag,
      );
    }

    return updated;
  }

  Future<void> deleteTodo(Todo todo) async {
    await _cacheService.deleteTodoLocal(todo.id, uuid: todo.localUuid);

    LogService.debug(
      '${AppStrings.optimisticDeleteCache} - ${AppStrings.id}${AppStrings.colonFormat}${todo.id}',
      tag: _tag,
    );

    final connected = await _connectivityService.isConnected;

    if (todo.id > 200) {
      LogService.info(
        '${AppStrings.todoDeletedLocallyOnly} - ${AppStrings.id}${AppStrings.colonFormat}${todo.id}',
        tag: _tag,
      );
      return;
    }

    if (connected && !todo.isLocalOnly) {
      try {
        await _apiService.deleteTodo(todo.id);

        LogService.info(
          AppStrings.todoDeletedOnServerRepo,
          tag: _tag,
        );
      } catch (e) {
        await _cacheService.saveTodo(todo);

        LogService.warning(
          AppStrings.failedToDeleteOnServerRestoring,
          tag: _tag,
          exception: e,
        );
      }
    } else {
      await _cacheService.addPendingOperation({
        'type': 'delete',
        'id': todo.id,
        'uuid': todo.localUuid,
      });

      LogService.info(
        AppStrings.todoDeletionQueuedForSyncRepo,
        tag: _tag,
      );
    }
  }

  Future<void> syncPendingOperations() async {
    final connected = await _connectivityService.isConnected;

    if (!connected) {
      LogService.info(
        AppStrings.cannotSyncOffline,
        tag: _tag,
      );
      return;
    }

    final ops = _cacheService.getPendingOperations();

    if (ops.isEmpty) {
      LogService.debug(
        AppStrings.noPendingOpsToSync,
        tag: _tag,
      );
      return;
    }

    LogService.info(
      '${AppStrings.startingSync} ${ops.length} ${AppStrings.pendingOps}',
      tag: _tag,
    );

    for (final op in ops) {
      try {
        final opType = op[AppStrings.type] ?? AppStrings.unknown;

        LogService.debug(
          '${AppStrings.syncingOperationType} - ${AppStrings.type}${AppStrings.colonFormat}$opType',
          tag: _tag,
        );

        switch (opType) {
          case 'create':
            final serverTodo = await _apiService.createTodo(
              title: op['title'],
              userId: op['userId'],
            );

            final uuid = op['uuid'];
            if (uuid != null) {
              await _cacheService.deleteTodoLocal(0, uuid: uuid);
            }

            await _cacheService.saveTodo(serverTodo);

            LogService.info(
              '${AppStrings.syncedCreateOp} - ${AppStrings.serverIdLabel}${AppStrings.colonFormat}${serverTodo.id}',
              tag: _tag,
            );
            break;

          case 'update':
            final cached =
            _cacheService.getCachedTodo(op['id'], uuid: op['uuid']);

            if (cached != null) {
              await _apiService.updateTodo(
                cached.copyWith(completed: op['completed']),
              );

              LogService.info(
                '${AppStrings.syncedUpdateOp} - ${AppStrings.id}${AppStrings.colonFormat}${op['id']}',
                tag: _tag,
              );
            }
            break;

          case 'delete':
            await _apiService.deleteTodo(op['id']);

            LogService.info(
              '${AppStrings.syncedDeleteOp} - ${AppStrings.id}${AppStrings.colonFormat}${op['id']}',
              tag: _tag,
            );
            break;
        }
      } catch (e) {
        LogService.warning(
          AppStrings.failedToSyncOp,
          tag: _tag,
          exception: e,
        );
      }
    }

    await _cacheService.clearPendingOperations();

    LogService.info(
      AppStrings.syncCompleted,
      tag: _tag,
    );
  }
}