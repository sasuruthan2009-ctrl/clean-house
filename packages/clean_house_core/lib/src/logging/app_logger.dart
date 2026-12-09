import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warning, error }

/// Lightweight, consistent logging abstraction for Clean House apps.
abstract final class AppLogger {
  static void debug(String message, {String tag = 'CleanHouse'}) {
    _log(LogLevel.debug, tag, message);
  }

  static void info(String message, {String tag = 'CleanHouse'}) {
    _log(LogLevel.info, tag, message);
  }

  static void warning(String message, {String tag = 'CleanHouse'}) {
    _log(LogLevel.warning, tag, message);
  }

  static void error(
    String message, {
    String tag = 'CleanHouse',
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(LogLevel.error, tag, message, error: error, stackTrace: stackTrace);
  }

  static void _log(
    LogLevel level,
    String tag,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!kDebugMode && level == LogLevel.debug) return;
    final prefix = '[${level.name.toUpperCase()}][$tag]';
    debugPrint('$prefix $message');
    if (error != null) {
      debugPrint('$prefix error: $error');
    }
    if (stackTrace != null && kDebugMode) {
      debugPrint('$prefix stackTrace:\n$stackTrace');
    }
  }
}
