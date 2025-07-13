import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

/// Configuración centralizada del sistema de logging
class LoggingConfig {
  static bool _initialized = false;

  /// Inicializa el sistema de logging
  static void initialize() {
    if (_initialized) return;

    // Configurar el nivel de logging según el modo de compilación
    if (kDebugMode) {
      Logger.root.level = Level.ALL;
    } else {
      Logger.root.level = Level.INFO;
    }

    // Configurar el listener para manejar los logs
    Logger.root.onRecord.listen((record) {
      if (kDebugMode) {
        // En modo debug, usar dart:developer log para mejor integración con DevTools
        developer.log(
          record.message,
          time: record.time,
          level: record.level.value,
          name: record.loggerName,
          error: record.error,
          stackTrace: record.stackTrace,
        );
      } else {
        // En producción, se puede configurar para enviar a un servicio de logging
        if (record.level >= Level.INFO) {
          // Aquí se podría implementar envío a servicios como Crashlytics, Sentry, etc.
          // Para evitar el warning de avoid_print, comentamos esta línea:
          // print('${record.level.name}: ${record.time}: ${record.loggerName}: ${record.message}');
        }
      }
    });

    _initialized = true;
  }

  /// Creates and returns a logger instance for a specific class or component
  /// Automatically initializes the logging system if not already done
  static Logger getLogger(String name) {
    if (!_initialized) {
      initialize();
    }
    return Logger(name);
  }
}
