import 'dart:convert';

import 'package:crm_mobile/app.dart';
import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/core/router/app_router.dart';
import 'package:crm_mobile/features/auth/auth_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.onFetch);

  final Future<ResponseBody> Function(RequestOptions options) onFetch;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) => onFetch(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, {int status = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

ResponseBody _unauthorized() => _json({
  'title': 'Unauthorized',
  'status': 401,
  'code': 'UNAUTHORIZED',
  'traceId': 'test-trace',
}, status: 401);

void main() {
  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await clearSession();
  });

  tearDown(() async {
    await clearSession();
  });

  test('background lock starts after the idle limit', () {
    final backgroundedAt = DateTime.utc(2026, 12, 29, 10);
    expect(shouldLockForInactivity(null, backgroundedAt), isFalse);
    expect(
      shouldLockForInactivity(
        backgroundedAt,
        backgroundedAt.add(const Duration(minutes: 14)),
      ),
      isFalse,
    );
    expect(
      shouldLockForInactivity(
        backgroundedAt,
        backgroundedAt.add(sessionIdleTimeout),
      ),
      isTrue,
    );
  });

  testWidgets('a signed-out start opens the sign-in screen', (tester) async {
    final dio = createDio(
      baseUrl: 'http://test/api/v1',
      adapter: _FakeAdapter((options) async => _json(<String, dynamic>{})),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [dioProvider.overrideWithValue(dio)],
        child: CrmApp(router: createAppRouter()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Organisation'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });

  test(
    'an expired access token refreshes once and retries the request',
    () async {
      await startSession(accessToken: 'old-access', refreshToken: 'refresh-1');
      final calls = <String>[];
      final dio = createDio(
        baseUrl: 'http://test/api/v1',
        adapter: _FakeAdapter((options) async {
          calls.add('${options.method} ${options.path}');
          if (options.path == '/auth/refresh') {
            expect(jsonDecode(jsonEncode(options.data)), {
              'refreshToken': 'refresh-1',
            });
            return _json({
              'accessToken': 'new-access',
              'refreshToken': 'refresh-2',
            });
          }
          if (options.headers['Authorization'] == 'Bearer new-access') {
            return _json({
              'items': <dynamic>[],
              'page': {
                'page': 0,
                'size': 20,
                'totalElements': 0,
                'totalPages': 0,
              },
            });
          }
          return _unauthorized();
        }),
      );
      addAuthInterceptor(dio);

      final response = await dio.get<Map<String, dynamic>>('/leads');

      expect(response.statusCode, 200);
      expect(calls, ['GET /leads', 'POST /auth/refresh', 'GET /leads']);
      expect(currentAccessToken, 'new-access');
      expect(currentRefreshToken, 'refresh-2');
      expect(sessionSignedIn.value, isTrue);
    },
  );

  test('a rejected refresh token clears the session', () async {
    await startSession(accessToken: 'old-access', refreshToken: 'revoked');
    final dio = createDio(
      baseUrl: 'http://test/api/v1',
      adapter: _FakeAdapter((options) async => _unauthorized()),
    );
    addAuthInterceptor(dio);

    try {
      await dio.get<Map<String, dynamic>>('/leads');
      fail('The request should fail with 401');
    } on DioException catch (error) {
      expect(error.response?.statusCode, 401);
    }

    expect(currentAccessToken, isNull);
    expect(currentRefreshToken, isNull);
    expect(sessionSignedIn.value, isFalse);
  });

  testWidgets('sign out revokes the session and returns to sign-in', (
    tester,
  ) async {
    await startSession(accessToken: 'access-1', refreshToken: 'refresh-1');
    Object? logoutBody;
    final dio = createDio(
      baseUrl: 'http://test/api/v1',
      adapter: _FakeAdapter((options) async {
        if (options.path == '/auth/logout' && options.method == 'POST') {
          logoutBody = options.data;
          return ResponseBody.fromString('', 204);
        }
        return _json(<String, dynamic>{});
      }),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [dioProvider.overrideWithValue(dio)],
        child: CrmApp(router: createAppRouter(initialLocation: '/profile')),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(jsonDecode(jsonEncode(logoutBody)), {'refreshToken': 'refresh-1'});
    expect(currentAccessToken, isNull);
    expect(sessionSignedIn.value, isFalse);
    expect(find.text('Organisation'), findsOneWidget);
  });
}
