import 'package:crm_api/crm_api.dart';
import 'package:crm_mobile/features/auth/auth_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Android emulator reaches the host machine at 10.0.2.2. Override at build time:
/// flutter build appbundle --dart-define=API_BASE_URL=https://crm.example.com/api/v1
///
/// A release build has no default server address. The release build script
/// requires API_BASE_URL so a store build never points at a developer machine.
const String defaultApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: kReleaseMode ? '' : 'http://10.0.2.2:8080/api/v1',
);

/// RFC 9457 Problem Details from the API, or a local transport failure.
class ApiProblem implements Exception {
  const ApiProblem({
    required this.status,
    required this.code,
    required this.title,
    required this.detail,
    required this.traceId,
  });

  final int status;
  final String code;
  final String title;
  final String detail;
  final String traceId;

  factory ApiProblem.fromResponse(Response<dynamic> response) {
    final dynamic data = response.data;
    final map = data is Map<String, dynamic> ? data : const <String, dynamic>{};
    final status = response.statusCode ?? 0;
    final code = map['code'];
    final title = map['title'];
    final detail = map['detail'];
    final traceId = map['traceId'];
    return ApiProblem(
      status: status,
      code: code is String ? code : 'HTTP_$status',
      title: title is String ? title : 'Request failed',
      detail: detail is String ? detail : '',
      traceId: traceId is String ? traceId : 'unknown',
    );
  }

  factory ApiProblem.fromDioException(DioException error) {
    final response = error.response;
    if (response != null) {
      return ApiProblem.fromResponse(response);
    }
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => const ApiProblem(
        status: 0,
        code: 'TIMEOUT',
        title: 'Request timed out',
        detail: 'Check your connection and try again.',
        traceId: 'none',
      ),
      DioExceptionType.connectionError => const ApiProblem(
        status: 0,
        code: 'OFFLINE',
        title: 'You are offline',
        detail: 'Check your connection and try again.',
        traceId: 'none',
      ),
      _ => const ApiProblem(
        status: 0,
        code: 'NETWORK_ERROR',
        title: 'Network error',
        detail: 'Check your connection and try again.',
        traceId: 'none',
      ),
    };
  }

  @override
  String toString() => 'ApiProblem($status, $code, traceId=$traceId)';
}

/// Builds the HTTP client for the generated `crm_api` package.
Dio createDio({
  String baseUrl = defaultApiBaseUrl,
  HttpClientAdapter? adapter,
}) {
  if (kReleaseMode && !baseUrl.startsWith('https://')) {
    throw StateError(
      'API_BASE_URL must start with https:// in release builds.',
    );
  }
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      headers: const {'Accept': 'application/json'},
    ),
  );
  if (adapter != null) {
    dio.httpClientAdapter = adapter;
  }
  return dio;
}

class _RefreshResult {
  const _RefreshResult(this.accessToken, {required this.sessionExpired});

  final String? accessToken;
  final bool sessionExpired;
}

/// Adds the bearer token to requests and refreshes an expired access token once
/// on 401. The refresh token rotates on each use. A rejected refresh token
/// clears the session, so the router returns to the sign-in screen.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._dio);

  final Dio _dio;
  Future<_RefreshResult>? _refreshInFlight;

  static const Set<String> _noBearerPaths = {
    '/auth/login',
    '/auth/refresh',
    '/auth/mfa/verify',
  };

  static bool _isAuthPath(String path) =>
      path.startsWith('/auth/') || path.startsWith('/me/mfa');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!_noBearerPaths.contains(options.path) &&
        options.headers['Authorization'] == null) {
      final token = currentAccessToken;
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final status = err.response?.statusCode;
    final options = err.requestOptions;
    final alreadyRetried = options.extra['authRetried'] == true;
    if (status != 401 || alreadyRetried || _isAuthPath(options.path)) {
      handler.next(err);
      return;
    }
    final refreshed = await _refresh();
    final newToken = refreshed.accessToken;
    if (newToken == null) {
      if (refreshed.sessionExpired) {
        await clearSession();
      }
      handler.next(err);
      return;
    }
    final retryOptions = options.copyWith(
      extra: {...options.extra, 'authRetried': true},
      headers: {...options.headers, 'Authorization': 'Bearer $newToken'},
    );
    try {
      final response = await _dio.fetch<dynamic>(retryOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<_RefreshResult> _refresh() {
    final inFlight = _refreshInFlight;
    if (inFlight != null) return inFlight;
    final future = _performRefresh();
    _refreshInFlight = future;
    future.whenComplete(() {
      if (identical(_refreshInFlight, future)) {
        _refreshInFlight = null;
      }
    });
    return future;
  }

  Future<_RefreshResult> _performRefresh() async {
    final refreshToken =
        currentRefreshToken ?? await readStoredToken(refreshTokenKey);
    if (refreshToken == null || refreshToken.isEmpty) {
      return const _RefreshResult(null, sessionExpired: true);
    }
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
        options: Options(headers: {'X-Client-Type': 'mobile'}),
      );
      final data = response.data ?? const <String, dynamic>{};
      final access = data['accessToken'];
      final nextRefresh = data['refreshToken'];
      if (access is String && access.isNotEmpty) {
        await startSession(
          accessToken: access,
          refreshToken: nextRefresh is String && nextRefresh.isNotEmpty
              ? nextRefresh
              : refreshToken,
        );
        return _RefreshResult(access, sessionExpired: false);
      }
      return const _RefreshResult(null, sessionExpired: true);
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      // 400/401/403 means the refresh token is no longer valid. A network
      // failure keeps the local session so the user can retry when online.
      final expired = code == 400 || code == 401 || code == 403;
      return _RefreshResult(null, sessionExpired: expired);
    } catch (_) {
      return const _RefreshResult(null, sessionExpired: false);
    }
  }
}

/// Adds the bearer and refresh interceptor to [dio].
void addAuthInterceptor(Dio dio) {
  dio.interceptors.add(AuthInterceptor(dio));
}

final dioProvider = Provider<Dio>((ref) {
  final dio = createDio();
  addAuthInterceptor(dio);
  ref.onDispose(dio.close);
  return dio;
});

final appConfigApiProvider = Provider<AppConfigApi>(
  (ref) => AppConfigApi(ref.watch(dioProvider), standardSerializers),
);
