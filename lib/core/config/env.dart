abstract class Env {
  static const baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  static const isProduction = bool.fromEnvironment(
    'IS_PRODUCTION',
    defaultValue: false,
  );

  static const _connectTimeout = int.fromEnvironment(
    'CONNECT_TIMEOUT',
    defaultValue: 30,
  );

  static const _receiveTimeout = int.fromEnvironment(
    'RECEIVE_TIMEOUT',
    defaultValue: 30,
  );

  static Duration get connectTimeout => Duration(seconds: _connectTimeout);
  static Duration get receiveTimeout => Duration(seconds: _receiveTimeout);
}