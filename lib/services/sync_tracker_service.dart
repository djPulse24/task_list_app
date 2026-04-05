import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_strings.dart';
import 'log_service.dart';

class SyncTrackerService {
  static const String _tag = AppStrings.tagCacheService;
  static const String _syncedTodosKey = 'synced_todos_ids';

  static Future<void> trackSyncedTodo(int serverId, String? localUuid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final syncedIds = prefs.getStringList(_syncedTodosKey) ?? [];

      final trackingId = '$serverId:$localUuid';
      if (!syncedIds.contains(trackingId)) {
        syncedIds.add(trackingId);
        await prefs.setStringList(_syncedTodosKey, syncedIds);

        LogService.debug(
          '${AppStrings.trackedSyncedTodo} - ${AppStrings.serverIdLabel}${AppStrings.colonFormat}$serverId, ${AppStrings.uuid}${AppStrings.colonFormat}$localUuid',
          tag: _tag,
        );
      }
    } catch (e) {
      LogService.warning(
        AppStrings.failedToTrackSyncedTodo,
        tag: _tag,
        exception: e,
      );
    }
  }

  static Future<List<int>> getSyncedTodoIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final syncedIds = prefs.getStringList(_syncedTodosKey) ?? [];

      return syncedIds
          .map((id) => int.tryParse(id.split(':')[0]) ?? 0)
          .where((id) => id != 0)
          .toList();
    } catch (e) {
      LogService.warning(
        AppStrings.failedToGetSyncedIds,
        tag: _tag,
        exception: e,
      );
      return [];
    }
  }

  static Future<bool> isSyncedTodo(int serverId) async {
    try {
      final syncedIds = await getSyncedTodoIds();
      return syncedIds.contains(serverId);
    } catch (_) {
      return false;
    }
  }

  static Future<void> clearTracking() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_syncedTodosKey);

      LogService.debug(
        AppStrings.clearedSyncedTracking,
        tag: _tag,
      );
    } catch (e) {
      LogService.warning(
        AppStrings.failedToClearTracking,
        tag: _tag,
        exception: e,
      );
    }
  }
}