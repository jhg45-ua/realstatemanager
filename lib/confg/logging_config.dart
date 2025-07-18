import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

// Centralized logging system configuration
class LoggingConfig {
  static bool _initialized = false;

  // Initializes the logging system
  static void initialize() {
    if (_initialized) return;

    // Set the logging level based on the build mode
    if (kDebugMode) {
      Logger.root.level = Level.ALL;
    } else {
      Logger.root.level = Level.INFO;
    }

    // Set the listener to handle the logs
    Logger.root.onRecord.listen((record) {
      if (kDebugMode) {
        // In debug mode, use dart:developer log for better integration with DevTools
        developer.log(
          record.message,
          time: record.time,
          level: record.level.value,
          name: record.loggerName,
          error: record.error,
          stackTrace: record.stackTrace,
        );
      }
    });
    _initialized = true;
  }

  // Creates and returns a logger instance for a specific class or component
  // Automatically initializes the logging system if not already done
  static Logger getLogger(String name) {
    if (!_initialized) {
      initialize();
    }
    return Logger(name);
  }
}
