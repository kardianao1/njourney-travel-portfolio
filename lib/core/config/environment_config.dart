import 'package:flutter_dotenv/flutter_dotenv.dart';

enum Environment {
  debug,
  production,
}

class EnvironmentConfig {
  static EnvironmentConfig? _instance;
  static EnvironmentConfig get instance {
    _instance ??= EnvironmentConfig._internal();
    return _instance!;
  }

  EnvironmentConfig._internal();

  late Environment _environment;
  String _apiBaseUrl = "https://prd.onjourney.id";
  String _appName = "OnJourney";
  bool _debugMode = true; 

  Environment get environment => _environment;
  String get apiBaseUrl => _apiBaseUrl;
  String get appName => _appName;
  bool get debugMode => _debugMode;

  Future<void> initialize() async {
    await _loadEnvironment();
    _parseEnvironment();
  }

  Future<void> _loadEnvironment() async {
    const environment = String.fromEnvironment('ENV', defaultValue: 'debug');
    
    switch (environment.toLowerCase()) {
      case 'production':
        await dotenv.load(fileName: '.env.production');
        break;
      case 'debug':
      default:
        await dotenv.load(fileName: '.env.debug');
        break;
    }
  }

  void _parseEnvironment() {
    final envString = dotenv.env['ENVIRONMENT'] ?? 'debug';
    _environment = envString == 'production' 
        ? Environment.production 
        : Environment.debug;
    
    _apiBaseUrl = dotenv.env['API_BASE_URL'] ?? 'https://staging.srv.onjourney.id';
    _appName = dotenv.env['APP_NAME'] ?? 'OnJourney Mobile';
    _debugMode = dotenv.env['DEBUG_MODE']?.toLowerCase() == 'true';
  }

  bool get isDebug => _environment == Environment.debug;
  bool get isProduction => _environment == Environment.production;
}
