import 'package:crm_api/crm_api.dart';
import 'package:crm_mobile/features/auth/auth_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Android emulator reaches the host machine at 10.0.2.2. Override at build time:
/// flutter run --dart-define=API_BASE_URL=https://crm.example.com/api/v1
const String defaultApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8080/api/v1',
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
/// Auth token, refresh and CSRF handling are added in Phase 2.
Dio createDio({
  String baseUrl = defaultApiBaseUrl,
  HttpClientAdapter? adapter,
}) {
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

final dioProvider = Provider<Dio>((ref) {
  final dio = createDio();
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (options.headers['Authorization'] == null) {
          final token = await readStoredToken(accessTokenKey);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        }
        handler.next(options);
      },
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

final appConfigApiProvider = Provider<AppConfigApi>(
  (ref) => AppConfigApi(ref.watch(dioProvider), standardSerializers),
);
