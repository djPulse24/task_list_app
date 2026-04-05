import 'package:flutter/foundation.dart';
import '../config/app_strings.dart';

enum LogLevel {
  debug,
  info,
  warning,
  error,
}

class LogService {
  static void debug(String message, {String? tag}) {
    _log(message, LogLevel.debug, tag);
  }

  static void info(String message, {String? tag}) {
    _log(message, LogLevel.info, tag);
  }

  static void warning(String message, {String? tag, dynamic exception}) {
    _log(message, LogLevel.warning, tag);
    if (exception != null) {
      _log('${AppStrings.exception}${AppStrings.colonFormat}$exception',
          LogLevel.warning, tag);
    }
  }

  static void error(String message, {String? tag, dynamic exception}) {
    _log(message, LogLevel.error, tag);
    if (exception != null) {
      _log('${AppStrings.exception}${AppStrings.colonFormat}$exception',
          LogLevel.error, tag);
    }
  }

  static void _log(String message, LogLevel level, String? tag) {
    if (!kDebugMode) return;

    final timestamp = DateTime.now().toIso8601String();
    final levelString = _getLevelString(level);
    final tagString = tag != null ? '[$tag]' : '';
    final formattedMessage =
        '${AppStrings.logPrefix} ${AppStrings.appName} $levelString $tagString $message ${AppStrings.logSeparator}$timestamp';

    debugPrint(formattedMessage);
  }

  static String _getLevelString(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return AppStrings.debugLevel;
      case LogLevel.info:
        return AppStrings.infoLevel;
      case LogLevel.warning:
        return AppStrings.warningLevel;
      case LogLevel.error:
        return AppStrings.errorLevel;
    }
  }
}