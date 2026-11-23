import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Centralized diagnostic logging for debug builds.
///
/// Production code must not use `print` or `debugPrint`; this facade keeps
/// diagnostics structured and strips them from release builds.
abstract final class AppLog {
  /// Writes a debug-level diagnostic when [kDebugMode] is enabled.
  ///
  /// @param message Human-readable diagnostic message.
  /// @param name Logical source name shown by developer tooling.
  static void debug(String message, {String name = 'Balance'}) {
    if (!kDebugMode) return;
    developer.log(message, name: name);
  }
}
