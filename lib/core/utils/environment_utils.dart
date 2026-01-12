import 'package:flutter/foundation.dart' show kDebugMode;

import 'package:onjourney_mobile/core/config/environment_config.dart';

class EnvironmentUtils {
  static String getApiBaseUrl() {
    return EnvironmentConfig.instance.apiBaseUrl;
  }

  static bool isDebugMode() {
    return EnvironmentConfig.instance.debugMode;
  }

  static bool isProductionMode() {
    return EnvironmentConfig.instance.isProduction;
  }

  static String getAppName() {
    return EnvironmentConfig.instance.appName;
  }

  static String getEnvironmentName() {
    return EnvironmentConfig.instance.environment.name;
  }

  static void log(String message) {
    if (isDebugMode()) {
      if (kDebugMode) {
        print('[${getEnvironmentName().toUpperCase()}] $message');
      }
    }
  }

  static void logError(String message, [dynamic error]) {
    if (isDebugMode()) {
      if (kDebugMode) {
        print('[${getEnvironmentName().toUpperCase()}] ERROR: $message');
      }
      if (error != null) {
        if (kDebugMode) {
          print('[${getEnvironmentName().toUpperCase()}] Error details: $error');
        }
      }
    }
  }
}
