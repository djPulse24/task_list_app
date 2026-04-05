import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_strings.dart';
import '../models/todo_model.dart';

class LocalCacheService {
  static const String _createdTodosKey = 'created_todos_cache';
  static const String _deletedIdsKey = 'deleted_todo_ids';

  Box<Todo>? _todoBox;
  List<Map<String, dynamic>>? _cachedPendingOps;

  final Map<String, int> _uuidToKeyMap = {};

  // ---------------------------------------------------------------------------
  // Stable key from UUID
  // ---------------------------------------------------------------------------

  int _stableKey(String uuid) {
    var hash = 0;
    for (final unit in uuid.codeUnits) {
      hash = (hash * 31 + unit) & 0x7FFFFFFF;
    }
    return hash == 0 ? 1 : hash;
  }

  Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TodoAdapter());
    }

    _todoBox = await Hive.openBox<Todo>(AppStrings.todoBoxName);
    _cachedPendingOps = await _loadPendingOpsFromPrefs();
  }

  Box<Todo> get _box {
    if (_todoBox == null || !_todoBox!.isOpen) {
      throw StateError(AppStrings.cacheNotInitialized);
    }
    return _todoBox!;
  }

  // ---------------------------------------------------------------------------
  // CREATED TODOS (UUID based)
  // ---------------------------------------------------------------------------

  Future<void> _saveCreatedTodos(List<Todo> todos) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_createdTodosKey) ?? [];

    final map = <String, Map<String, dynamic>>{};

    for (final j in existing) {
      final decoded = jsonDecode(j);
      final key = decoded['localUuid'] ?? decoded['id'].toString();
      map[key] = decoded;
    }

    for (final t in todos) {
      final key = t.localUuid ?? t.id.toString();
      map[key] = t.toJson();
    }

    await prefs.setStringList(
      _createdTodosKey,
      map.values.map(jsonEncode).toList(),
    );
  }

  Future<List<Todo>> _loadCreatedTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_createdTodosKey) ?? [];

    return list.map((e) => Todo.fromJson(jsonDecode(e))).toList();
  }

  // ---------------------------------------------------------------------------
  // DELETE IDS
  // ---------------------------------------------------------------------------

  Future<Set<int>> _getDeletedIds() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_deletedIdsKey) ?? [];

    return list.map((e) => int.tryParse(e) ?? -1).toSet();
  }

  // ---------------------------------------------------------------------------
  // SAVE ALL TODOS
  // ---------------------------------------------------------------------------

  Future<void> saveTodos(List<Todo> apiTodos) async {
    final box = _box;

    final deletedIds = await _getDeletedIds();
    final createdTodos = await _loadCreatedTodos();

    final localTodos = box.values.where((t) => t.localUuid != null).toList();

    await box.clear();
    _uuidToKeyMap.clear();

    // 1. Save API todos (skip deleted)
    for (final t in apiTodos) {
      if (!deletedIds.contains(t.id)) {
        await box.put(t.id, t);
      }
    }

    // 2. Restore created todos (UUID based)
    for (final t in createdTodos) {
      if (t.localUuid != null) {
        final key = _stableKey(t.localUuid!);
        await box.put(key, t);
        _uuidToKeyMap[t.localUuid!] = key;
      }
    }

    // 3. Restore local-only todos
    for (final t in localTodos) {
      final key = _stableKey(t.localUuid!);
      await box.put(key, t);
      _uuidToKeyMap[t.localUuid!] = key;
    }
  }

  // ---------------------------------------------------------------------------
  // SAVE SINGLE TASK
  // ---------------------------------------------------------------------------

  Future<void> saveTodo(Todo todo) async {
    if (todo.localUuid != null) {
      final key = _stableKey(todo.localUuid!);
      await _box.put(key, todo);
      _uuidToKeyMap[todo.localUuid!] = key;

      if (!todo.isLocalOnly) {
        await _saveCreatedTodos([todo]);
      }
    } else {
      await _box.put(todo.id, todo);
    }
  }

  // ---------------------------------------------------------------------------
  // DELETE TASK
  // ---------------------------------------------------------------------------

  Future<void> deleteTodoLocal(int id, {String? uuid}) async {
    if (uuid != null) {
      final key = _uuidToKeyMap[uuid] ?? _stableKey(uuid);
      await _box.delete(key);
      _uuidToKeyMap.remove(uuid);

      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_createdTodosKey) ?? [];

      final updated = list.where((j) {
        final decoded = jsonDecode(j);
        return decoded['localUuid'] != uuid;
      }).toList();

      await prefs.setStringList(_createdTodosKey, updated);

      return;
    }
  }

  // ---------------------------------------------------------------------------
  // GET TODOS
  // ---------------------------------------------------------------------------

  List<Todo> getCachedTodos() {
    final todos = _box.values.toList();

    todos.sort((a, b) => b.id.compareTo(a.id));

    return todos;
  }

  Todo? getCachedTodo(int id, {String? uuid}) {
    if (uuid != null) {
      final key = _uuidToKeyMap[uuid] ?? _stableKey(uuid);
      return _box.get(key);
    }
    return _box.get(id);
  }

  bool get hasCachedData => _box.isNotEmpty;

  // ---------------------------------------------------------------------------
  // PENDING OPS
  // ---------------------------------------------------------------------------

  Future<void> addPendingOperation(Map<String, dynamic> op) async {
    _cachedPendingOps ??= [];
    _cachedPendingOps!.add(op);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        AppStrings.pendingOpsKey, json.encode(_cachedPendingOps));
  }

  List<Map<String, dynamic>> getPendingOperations() {
    return _cachedPendingOps ?? [];
  }

  Future<void> clearPendingOperations() async {
    _cachedPendingOps = [];

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppStrings.pendingOpsKey);
  }

  Future<List<Map<String, dynamic>>> _loadPendingOpsFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppStrings.pendingOpsKey);

    if (raw == null) return [];

    return (json.decode(raw) as List).cast<Map<String, dynamic>>();
  }

  // ---------------------------------------------------------------------------
  // CLEANUP
  // ---------------------------------------------------------------------------

  Future<void> clear() async {
    await _box.clear();
    _uuidToKeyMap.clear();
  }

  Future<void> dispose() async {
    await _todoBox?.close();
  }
}
