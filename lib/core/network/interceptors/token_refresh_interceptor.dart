import 'dart:async';
import 'package:dio/dio.dart';
import '../../config/app_constants.dart';
import '../../storage/token_storage.dart';

class TokenRefreshInterceptor extends Interceptor {
  final TokenStorage _tokenStorage;
  final Dio _dio;

  bool _isRefreshing = false;
  final List<_QueuedRequest> _queue = [];

  TokenRefreshInterceptor(this._tokenStorage, this._dio);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    final path = err.requestOptions.path;
    final isAuthEndpoint = [
      AppConstants.endpointLogin,
      AppConstants.endpointRefresh,
    ].any((e) => path.contains(e));

    if (isAuthEndpoint) {
      await _tokenStorage.clearAll();
      handler.next(err);
      return;
    }

    if (_isRefreshing) {
      final completer = Completer<Response>();
      _queue.add(_QueuedRequest(options: err.requestOptions, completer: completer));
      try {
        final response = await completer.future;
        handler.resolve(response);
      } catch (e) {
        handler.next(err);
      }
      return;
    }

    _isRefreshing = true;
    try {
      final newToken = await _doRefresh();
      final retried = await _retryRequest(err.requestOptions, newToken);
      handler.resolve(retried);
      _flushQueue(newToken: newToken, error: null);
    } catch (e) {
      await _tokenStorage.clearAll();
      _flushQueue(newToken: null, error: e);
      handler.next(err);
    } finally {
      _isRefreshing = false;
    }
  }

  Future<String> _doRefresh() async {
    final refreshToken = await _tokenStorage.getRefreshToken();
    if (refreshToken == null) throw Exception('No refresh token');

    final response = await _dio.post(
      AppConstants.endpointRefresh,
      data: {'refreshToken': refreshToken},
    );

    final newToken = response.data['data']['accessToken'] as String;
    await _tokenStorage.saveAccessToken(newToken);
    return newToken;
  }

  Future<Response> _retryRequest(RequestOptions options, String token) {
    return _dio.request(
      options.path,
      data: options.data,
      queryParameters: options.queryParameters,
      options: Options(
        method: options.method,
        headers: {...options.headers, 'Authorization': 'Bearer $token'},
      ),
    );
  }

  void _flushQueue({required String? newToken, required Object? error}) {
    for (final req in _queue) {
      if (newToken != null) {
        _retryRequest(req.options, newToken)
            .then(req.completer.complete)
            .catchError(req.completer.completeError);
      } else {
        req.completer.completeError(error ?? Exception('Refresh failed'));
      }
    }
    _queue.clear();
  }
}

class _QueuedRequest {
  final RequestOptions options;
  final Completer<Response> completer;
  const _QueuedRequest({required this.options, required this.completer});
}