import 'dart:convert';

import 'package:crm_mobile/app.dart';
import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/core/router/app_router.dart';
import 'package:crm_mobile/features/auth/auth_storage.dart';
import 'package:crm_mobile/features/leads/lead_journey_panel.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

Map<String, dynamic> _me() => <String, dynamic>{
  'id': 'u-1',
  'email': 'owner@acme.test',
  'name': 'Owner',
  'role': 'ADMIN',
  'mfaEnabled': false,
  'mfaRequired': false,
  'organization': {
    'id': 'o-1',
    'name': 'Acme Realty',
    'slug': 'acme-realty',
    'timezone': 'Asia/Kolkata',
    'currency': 'INR',
  },
};

Dio _dio(Future<ResponseBody> Function(RequestOptions options) handler) =>
    createDio(baseUrl: 'http://test/api/v1', adapter: _FakeAdapter(handler));

Widget _app(Dio dio, {String initialLocation = '/sign-in'}) {
  return ProviderScope(
    overrides: [dioProvider.overrideWithValue(dio)],
    child: CrmApp(router: createAppRouter(initialLocation: initialLocation)),
  );
}

void main() {
  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await clearSession();
  });

  tearDown(() async {
    await clearSession();
  });

  testWidgets('sign-in asks only for email and password', (tester) async {
    final dio = _dio((options) async => _json(<String, dynamic>{}));
    await tester.pumpWidget(_app(dio));
    await tester.pumpAndSettle();

    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Organisation'), findsNothing);
    expect(find.widgetWithText(ElevatedButton, 'Sign in'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Show password'), findsNothing);
    expect(find.byTooltip('Show password'), findsOneWidget);
  });

  testWidgets('wrong password shows a clear message and keeps the email', (
    tester,
  ) async {
    final dio = _dio(
      (options) async => _json({
        'title': 'Unauthorized',
        'status': 401,
        'code': 'INVALID_CREDENTIALS',
      }, status: 401),
    );
    await tester.pumpWidget(_app(dio));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'owner@acme.test');
    await tester.enterText(find.byType(TextField).at(1), 'wrong passphrase');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(
      find.text('Email or password is not correct. Check both and try again.'),
      findsOneWidget,
    );
    final email = tester.widget<TextField>(find.byType(TextField).at(0));
    expect(email.controller?.text, 'owner@acme.test');
  });

  testWidgets(
    'a password matching two workspaces opens the workspace chooser',
    (tester) async {
      final calls = <String>[];
      final dio = _dio((options) async {
        calls.add('${options.method} ${options.path}');
        if (options.path == '/auth/login') {
          return _json({
            'workspaceSelectionRequired': true,
            'workspaceToken': 'ws-token',
            'expiresAt': '2027-01-02T10:05:00Z',
            'workspaces': [
              {'name': 'Acme Realty', 'slug': 'acme-realty'},
              {'name': 'Beta Homes', 'slug': 'beta-homes'},
            ],
          });
        }
        if (options.path == '/auth/workspace') {
          return _json({
            'mfaRequired': false,
            'accessToken': 'access-1',
            'refreshToken': 'refresh-1',
            'user': _me(),
          });
        }
        if (options.path == '/me') return _json(_me());
        return _json({
          'items': [],
          'page': {'totalElements': 0},
        });
      });
      await tester.pumpWidget(_app(dio));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'owner@acme.test');
      await tester.enterText(
        find.byType(TextField).at(1),
        'a long passphrase 42',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Which workspace?'), findsOneWidget);
      await tester.tap(find.text('Beta Homes'));
      await tester.pumpAndSettle();

      expect(currentAccessToken, 'access-1');
      expect(sessionSignedIn.value, isTrue);
      expect(calls, contains('POST /auth/workspace'));
      final workspaceCall = calls.lastWhere((c) => c == 'POST /auth/workspace');
      expect(workspaceCall, 'POST /auth/workspace');
    },
  );

  testWidgets('an invitation link sets the password and lands on Home', (
    tester,
  ) async {
    final dio = _dio((options) async {
      if (options.path == '/auth/invitations/accept') {
        final body = options.data as Map<String, dynamic>;
        expect(body['token'], 'invite-token');
        return _json({
          'mfaRequired': false,
          'accessToken': 'invite-access',
          'refreshToken': 'invite-refresh',
          'user': _me(),
        });
      }
      if (options.path == '/me') return _json(_me());
      return _json({
        'items': [],
        'page': {'totalElements': 0},
      });
    });
    await tester.pumpWidget(
      _app(dio, initialLocation: '/accept-invitation?token=invite-token'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Activate account'), findsWidgets);
    await tester.enterText(
      find.byType(TextField).at(0),
      'a long unique passphrase 77',
    );
    await tester.enterText(
      find.byType(TextField).at(1),
      'a long unique passphrase 77',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Activate account'));
    await tester.pumpAndSettle();

    expect(currentAccessToken, 'invite-access');
    expect(find.text('Home'), findsWidgets);
  });

  testWidgets('journey panel shows an honest no-next-action state', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LeadJourneyPanel(
            journey: {
              'leadId': 'lead-1',
              'stage': {'id': 's-1', 'name': 'New', 'category': 'OPEN'},
              'timezone': 'Asia/Kolkata',
              'generatedAt': '2027-01-02T10:00:00Z',
              'nextAction': null,
              'tracker': null,
              'upcoming': [],
              'history': [],
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('No next action'), findsOneWidget);
  });

  testWidgets('journey panel shows status words for done and overdue steps', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LeadJourneyPanel(
            journey: {
              'leadId': 'lead-1',
              'stage': {'id': 's-1', 'name': 'New', 'category': 'OPEN'},
              'timezone': 'Asia/Kolkata',
              'generatedAt': '2027-01-02T10:00:00Z',
              'nextAction': {
                'kind': 'FOLLOW_UP',
                'id': 't-1',
                'title': 'Follow-up: Call',
                'scheduledAt': '2026-12-30T05:00:00Z',
                'status': 'OVERDUE',
                'overdueByDays': 3,
              },
              'tracker': {
                'kind': 'FOLLOW_UP',
                'id': 't-1',
                'title': 'Follow-up: Call',
                'status': 'OVERDUE',
                'steps': [
                  {
                    'key': 'SCHEDULED',
                    'label': 'Scheduled',
                    'status': 'DONE',
                    'at': '2026-12-28T05:00:00Z',
                    'actor': {'id': 'u-1', 'name': 'Asha Rao'},
                  },
                  {
                    'key': 'REMINDER',
                    'label': 'Reminder time',
                    'status': 'DONE',
                  },
                  {
                    'key': 'DUE',
                    'label': 'Due',
                    'status': 'OVERDUE',
                    'at': '2026-12-30T05:00:00Z',
                  },
                  {'key': 'OUTCOME', 'label': 'Outcome', 'status': 'UPCOMING'},
                ],
              },
              'upcoming': [],
              'history': [],
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Overdue by 3 days'), findsOneWidget);
    expect(find.text('Completed'), findsWidgets);
    expect(find.text('Overdue'), findsWidgets);
    expect(find.text('Scheduled'), findsWidgets);
  });
}
