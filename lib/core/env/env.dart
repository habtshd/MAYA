import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  static String get apiUrl => dotenv.isInitialized ? (dotenv.env['API_URL'] ?? 'https://api.maya.app/v1') : 'https://api.maya.app/v1';
  static String get environment => dotenv.isInitialized ? (dotenv.env['ENVIRONMENT'] ?? 'development') : 'development';
}
