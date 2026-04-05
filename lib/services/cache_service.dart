import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_strings.dart';
import '../models/todo_model.dart';
import 'log_service.dart';

class LocalCacheService {
  static const String _tag = AppStrings.tagCacheService;
  static const String _createdTodosKey = 'created_todos_cache';
  static const String _deletedIdsKey = 'deleted_todo_ids';

  Box<Todo>? _todoBox;
  List<Map<String, dynamic>>? _cachedPendingOps;
  final Map<String, int> _uuidToKeyMap = {};

  Future<void> init() async {
    try {
      LogService.info(AppStrings.initializingCacheService, tag: _tag);
      await Hive.initFlutter();
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(TodoAdapter());
        LogService.debug(AppStrings.registeredTodoAdapter, tag: _tag);
      }
      _todoBox = await Hive.openBox<Todo>(AppStrings.todoBoxName);

      _cachedPendingOps = await _loadPendingOpsFromPrefs();
      final todoCount = _todoBox?.length ?? 0;
      final opsCount = _cachedPendingOps?.length ?? 0;
      LogService.info(
        '${AppStrings.cacheInitialized}. ${AppStrings.cachedTodos}${AppStrings.colonFormat}$todoCount, ${AppStrings.pendingOps}${AppStrings.colonFormat}$opsCount',
        tag: _tag,
      );
    } catch (e) {
      LogService.error(AppStrings.failedToInitializeCache,
          tag: _tag, exception: e);
      rethrow;
    }
  }

  Box<Todo> get _box {
    if (_todoBox == null || !_todoBox!.isOpen) {
      throw StateError(AppStrings.cacheNotInitialized);
    }
    return _todoBox!;
  }

  // ---------------------------------------------------------------------------
  // Deleted IDs tombstone — prevents deleted todos from being restored on refresh
  // ---------------------------------------------------------------------------

  Future<void> _addDeletedId(int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existing = prefs.getStringList(_deletedIdsKey) ?? [];
      if (!existing.contains(id.toString())) {
        existing.add(id.toString());
        await prefs.setStringList(_deletedIdsKey, existing);
        LogService.debug('Recorded deleted id: $id', tag: _tag);
      }
    } catch (e) {
      LogService.warning('Failed to record deleted id: $id',
          tag: _tag, exception: e);
    }
  }

  Future<Set<int>> _getDeletedIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_deletedIdsKey) ?? [];
      return list.map((e) => int.tryParse(e) ?? -1).toSet();
    } catch (e) {
      LogService.warning('Failed to load deleted ids', tag: _tag, exception: e);
      return {};
    }
  }

  // ---------------------------------------------------------------------------
  // Created todos persistence
  // ---------------------------------------------------------------------------

  /// Save created (server-confirmed) todos to persistent storage so they
  /// survive a full Hive clear during refresh.
  Future<void> _saveCreatedTodos(List<Todo> todos) async {
    try {
      final createdTodos = todos.where((t) => !t.isLocalOnly).toList();
      if (createdTodos.isEmpty) return;

      final prefs = await SharedPreferences.getInstance();
      final jsonList =
      createdTodos.map((t) => jsonEncode(t.toJson())).toList();
      await prefs.setStringList(_createdTodosKey, jsonList);

      LogService.debug(
          'Saved ${createdTodos.length} created todos to persistent storage',
          tag: _tag);
    } catch (e) {
      LogService.warning('Failed to save created todos',
          tag: _tag, exception: e);
    }
  }

  /// Load created todos from persistent storage.
  Future<List<Todo>> _loadCreatedTodos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = prefs.getStringList(_createdTodosKey) ?? [];
      if (jsonList.isEmpty) return [];

      final todos =
      jsonList.map((j) => Todo.fromJson(jsonDecode(j))).toList();
      LogService.debug(
          'Loaded ${todos.length} created todos from persistent storage',
          tag: _tag);
      return todos;
    } catch (e) {
      LogService.warning('Failed to load created todos',
          tag: _tag, exception: e);
      return [];
    }
  }

  // ---------------------------------------------------------------------------
  // Core CRUD
  // ---------------------------------------------------------------------------

  Future<void> saveTodos(List<Todo> todos) async {
    try {
      LogService.debug(
          '${AppStrings.savingTodosToCache} - ${AppStrings.totalLabel}${AppStrings.colonFormat}${todos.length}',
          tag: _tag);

      final box = _box;
      final deletedIds = await _getDeletedIds();

      // Capture local-only todos before clearing — skip deleted ones
      final currentCached = box.values.toList();
      final localOnly = currentCached
          .where((t) => t.isLocalOnly && !deletedIds.contains(t.id))
          .toList();

      // Load previously created todos and filter out any that were deleted
      final previouslyCreatedTodos = (await _loadCreatedTodos())
          .where((t) => !deletedIds.contains(t.id))
          .toList();

      LogService.debug(
          'Previously created todos (after deletion filter): ${previouslyCreatedTodos.length}',
          tag: _tag);

      await box.clear();
      _uuidToKeyMap.clear();

      // Save API todos, skipping any the user deleted locally
      final serverTodos =
      todos.where((t) => !deletedIds.contains(t.id)).toList();
      final Map<dynamic, Todo> serverMap = {
        for (var t in serverTodos) t.id: t
      };
      await box.putAll(serverMap);

      // Re-add previously created todos if they aren't in the API response
      for (final createdTodo in previouslyCreatedTodos) {
        final existsInApi = todos.any((t) => t.id == createdTodo.id);
        if (!existsInApi) {
          await box.put(createdTodo.id, createdTodo);
          LogService.debug(
              'Restored created todo - id: ${createdTodo.id}, title: ${createdTodo.title}',
              tag: _tag);
        }
      }

      // Re-add local-only todos
      for (final todo in localOnly) {
        if (todo.localUuid != null) {
          final hashKey = todo.localUuid.hashCode & 0x7FFFFFFF;
          await box.put(hashKey, todo);
          _uuidToKeyMap[todo.localUuid!] = hashKey;
        }
      }

      await _updateLastSync();
      LogService.info(
          '${AppStrings.successfullySavedTodosToCache} - API: ${serverTodos.length}, Restored: ${previouslyCreatedTodos.length}, Local: ${localOnly.length}',
          tag: _tag);
    } catch (e) {
      LogService.error(AppStrings.failedToSaveTodos, tag: _tag, exception: e);
      rethrow;
    }
  }

  Future<void> saveTodo(Todo todo) async {
    try {
      LogService.debug(
          '${AppStrings.savingTodo} - ${AppStrings.id}${AppStrings.colonFormat}${todo.id}, isLocalOnly: ${todo.isLocalOnly}',
          tag: _tag);

      if (todo.isLocalOnly && todo.localUuid != null) {
        final hashKey = todo.localUuid.hashCode & 0x7FFFFFFF;
        await _box.put(hashKey, todo);
        _uuidToKeyMap[todo.localUuid!] = hashKey;
        LogService.debug('Saved local todo', tag: _tag);
      } else {
        await _box.put(todo.id, todo);

        // Persist server-confirmed todos so they survive refresh cycles
        if (!todo.isLocalOnly) {
          await _saveCreatedTodos([todo]);
        }

        LogService.debug('Saved server todo with id: ${todo.id}', tag: _tag);
      }
    } catch (e) {
      LogService.error(AppStrings.failedToSaveTodo, tag: _tag, exception: e);
      rethrow;
    }
  }

  Future<void> deleteTodoLocal(int id, {String? uuid}) async {
    try {
      LogService.debug(
          'Deleting todo from cache - id: $id, uuid: $uuid', tag: _tag);

      if (uuid != null) {
        final hashKey = _uuidToKeyMap[uuid] ?? (uuid.hashCode & 0x7FFFFFFF);
        await _box.delete(hashKey);
        _uuidToKeyMap.remove(uuid);
      } else {
        await _box.delete(id);
      }

      // Tombstone this id so saveTodos() never restores it during refresh
      await _addDeletedId(id);

      // Also scrub it from the created-todos persistent store immediately
      try {
        final prefs = await SharedPreferences.getInstance();
        final jsonList = prefs.getStringList(_createdTodosKey) ?? [];
        final updated = jsonList.where((j) {
          try {
            final decoded = jsonDecode(j) as Map<String, dynamic>;
            return decoded['id'] != id;
          } catch (_) {
            return true;
          }
        }).toList();
        await prefs.setStringList(_createdTodosKey, updated);
      } catch (e) {
        LogService.warning(
            'Failed to scrub deleted todo from created-todos store',
            tag: _tag,
            exception: e);
      }

      LogService.debug('Deleted todo with id: $id', tag: _tag);
    } catch (e) {
      LogService.error(AppStrings.failedToDeleteTodoFromCache,
          tag: _tag, exception: e);
      rethrow;
    }
  }

  List<Todo> getCachedTodos() {
    try {
      final todos = _box.values.toList()
        ..sort((a, b) {
          if (a.isLocalOnly && !b.isLocalOnly) return 1;
          if (!a.isLocalOnly && b.isLocalOnly) return -1;
          return b.id.compareTo(a.id);
        });
      LogService.debug(
          'Retrieved todos from cache - Total: ${todos.length}', tag: _tag);
      return todos;
    } catch (e) {
      LogService.error(AppStrings.failedToGetCachedTodos,
          tag: _tag, exception: e);
      return [];
    }
  }

  Todo? getCachedTodo(int id, {String? uuid}) {
    try {
      if (uuid != null) {
        final hashKey = _uuidToKeyMap[uuid] ?? (uuid.hashCode & 0x7FFFFFFF);
        return _box.get(hashKey);
      } else {
        return _box.get(id);
      }
    } catch (e) {
      LogService.error('Failed to get cached todo - id: $id',
          tag: _tag, exception: e);
      return null;
    }
  }

  bool get hasCachedData => _box.isNotEmpty;

  // ---------------------------------------------------------------------------
  // Pending operations
  // ---------------------------------------------------------------------------

  Future<void> addPendingOperation(Map<String, dynamic> operation) async {
    try {
      final opType = operation[AppStrings.type] ?? AppStrings.unknown;
      LogService.info('Adding pending operation - type: $opType', tag: _tag);
      _cachedPendingOps ??= [];
      _cachedPendingOps!.add(operation);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          AppStrings.pendingOpsKey, json.encode(_cachedPendingOps));
    } catch (e) {
      LogService.error(AppStrings.failedToAddPendingOperation,
          tag: _tag, exception: e);
      rethrow;
    }
  }

  Future<void> clearPendingOperations() async {
    try {
      LogService.info(AppStrings.clearingPendingOperations, tag: _tag);
      _cachedPendingOps = [];
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppStrings.pendingOpsKey);
    } catch (e) {
      LogService.error(AppStrings.failedToClearPendingOperations,
          tag: _tag, exception: e);
      rethrow;
    }
  }

  List<Map<String, dynamic>> getPendingOperations() {
    final count = _cachedPendingOps?.length ?? 0;
    LogService.debug(
        'Getting cached pending operations - count: $count', tag: _tag);
    return _cachedPendingOps ?? [];
  }

  Future<List<Map<String, dynamic>>> loadPendingOperations() async {
    try {
      final ops = await _loadPendingOpsFromPrefs();
      LogService.info(
          'Loaded ${ops.length} pending operations from preferences',
          tag: _tag);
      _cachedPendingOps = ops;
      return ops;
    } catch (e) {
      LogService.error(AppStrings.failedToLoadPendingOperations,
          tag: _tag, exception: e);
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _loadPendingOpsFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppStrings.pendingOpsKey);
    if (raw == null) return [];
    try {
      final List<dynamic> list = json.decode(raw);
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      LogService.warning(AppStrings.failedToParseOperations, tag: _tag);
      return [];
    }
  }

  // ---------------------------------------------------------------------------
  // Sync timestamp
  // ---------------------------------------------------------------------------

  Future<void> _updateLastSync() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final timestamp = DateTime.now().toIso8601String();
      await prefs.setString(AppStrings.lastSyncKey, timestamp);
      LogService.debug('Updated last sync timestamp: $timestamp', tag: _tag);
    } catch (e) {
      LogService.warning(AppStrings.failedToUpdateLastSync,
          tag: _tag, exception: e);
    }
  }

  Future<DateTime?> getLastSync() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(AppStrings.lastSyncKey);
      if (raw == null) return null;
      final dateTime = DateTime.tryParse(raw);
      if (dateTime != null) {
        LogService.debug('Last sync: $raw', tag: _tag);
      }
      return dateTime;
    } catch (e) {
      LogService.warning(AppStrings.failedToGetLastSync,
          tag: _tag, exception: e);
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  Future<void> clear() async {
    try {
      LogService.info(AppStrings.clearingAllCache, tag: _tag);
      await _box.clear();
      _cachedPendingOps = [];
      _uuidToKeyMap.clear();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppStrings.pendingOpsKey);
      await prefs.remove(AppStrings.lastSyncKey);
      await prefs.remove(_createdTodosKey);
      await prefs.remove(_deletedIdsKey); // clear tombstones on full reset
      LogService.info(AppStrings.cacheCleared, tag: _tag);
    } catch (e) {
      LogService.error(AppStrings.failedToClearCache, tag: _tag, exception: e);
      rethrow;
    }
  }

  Future<void> dispose() async {
    try {
      LogService.info(AppStrings.disposingCacheService, tag: _tag);
      await _todoBox?.close();
    } catch (e) {
      LogService.error(AppStrings.errorDisposingCacheService,
          tag: _tag, exception: e);
    }
  }
}