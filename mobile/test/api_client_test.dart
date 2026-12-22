import 'package:crm_mobile/core/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('createDio uses the given base URL and timeouts', () {
    final dio = createDio(baseUrl: 'http://localhost:8080/api/v1');

    expect(dio.options.baseUrl, 'http://localhost:8080/api/v1');
    expect(dio.options.connectTimeout, const Duration(seconds: 10));
    expect(dio.options.receiveTimeout, const Duration(seconds: 20));
  });

  test('ApiProblem parses RFC 9457 Problem Details from a response', () {
    final response = Response<dynamic>(
      requestOptions: RequestOptions(path: '/app-config'),
      statusCode: 404,
      data: {
        'type': 'about:blank',
        'title': 'Not Found',
        'status': 404,
        'code': 'NOT_FOUND',
        'traceId': 'trace-12345',
      },
    );

    final problem = ApiProblem.fromResponse(response);

    expect(problem.status, 404);
    expect(problem.code, 'NOT_FOUND');
    expect(problem.title, 'Not Found');
    expect(problem.traceId, 'trace-12345');
  });

  test('ApiProblem maps offline failures', () {
    final error = DioException(
      requestOptions: RequestOptions(path: '/app-config'),
      type: DioExceptionType.connectionError,
    );

    final problem = ApiProblem.fromDioException(error);

    expect(problem.code, 'OFFLINE');
    expect(problem.status, 0);
  });

  test('ApiProblem falls back when the body is not Problem Details', () {
    final response = Response<dynamic>(
      requestOptions: RequestOptions(path: '/app-config'),
      statusCode: 503,
      data: 'unavailable',
    );

    final problem = ApiProblem.fromResponse(response);

    expect(problem.code, 'HTTP_503');
    expect(problem.traceId, 'unknown');
  });
}
