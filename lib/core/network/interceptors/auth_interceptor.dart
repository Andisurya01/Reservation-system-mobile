import 'package:dio/dio.dart';
import '../../config/app_constants.dart';
import '../../storage/token_storage.dart';

class AuthInterceptor extends Interceptor {
  final TokenStorage _tokenStorage;
  AuthInterceptor(this._tokenStorage);

  static const _publicEndpoints = [
    AppConstants.endpointLogin,
    AppConstants.endpointRefresh,
    AppConstants.endpointForgotPassword,
    AppConstants.endpointVerifyOtp,
    AppConstants.endpointResetPassword,
  ];

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final isPublic = _publicEndpoints.any((e) => options.path.contains(e));

    if (!isPublic) {
      final token = await _tokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }
}