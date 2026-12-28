import 'dart:convert';

import 'package:crm_mobile/app.dart';
import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/core/router/app_router.dart';
import 'package:crm_mobile/core/theme/tokens.dart';
import 'package:crm_mobile/features/auth/auth_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _EmptyAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = switch (options.path) {
      '/leads' => {
        'items': <dynamic>[],
        'page': {'page': 0, 'size': 50, 'totalElements': 0, 'totalPages': 0},
      },
      '/follow-ups' || '/site-visits' || '/notifications' => {
        'items': <dynamic>[],
        'page': {'page': 0, 'size': 5, 'totalElements': 0, 'totalPages': 0},
      },
      '/properties' => {
        'items': <dynamic>[],
        'page': {'page': 0, 'size': 50, 'totalElements': 0, 'totalPages': 0},
      },
      _ => <String, dynamic>{},
    };
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Widget _app({String? initialLocation}) {
  return ProviderScope(
    overrides: [
      dioProvider.overrideWithValue(createDio(adapter: _EmptyAdapter())),
    ],
    child: initialLocation == null
        ? const CrmApp()
        : CrmApp(router: createAppRouter(initialLocation: initialLocation)),
  );
}

void main() {
  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await startSession(
      accessToken: 'test-access',
      refreshToken: 'test-refresh',
    );
  });

  tearDown(() async {
    await clearSession();
  });

  testWidgets(
    'shows the Home screen with the DEV badge and five destinations',
    (tester) async {
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();

      expect(find.text('Real Estate CRM'), findsOneWidget);
      expect(find.text('DEV'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Home'), findsNWidgets(2));
      expect(find.text('Leads'), findsOneWidget);
      expect(find.text('Follow-ups'), findsOneWidget);
      expect(find.text('Properties'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.textContaining('Overdue: 0'), findsOneWidget);
    },
  );

  testWidgets('uses design token colours in the theme', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final BuildContext context = tester.element(find.byType(Scaffold).first);
    final ThemeData theme = Theme.of(context);

    expect(theme.colorScheme.primary, DesignTokens.color_primary_500);
    expect(theme.scaffoldBackgroundColor, DesignTokens.color_surface_page);
    expect(theme.appBarTheme.backgroundColor, DesignTokens.color_primary_800);
    expect(
      theme.textTheme.headlineSmall?.fontWeight,
      DesignTokens.type_xl_weight,
    );
    expect(
      theme.textTheme.titleMedium?.fontWeight,
      DesignTokens.typography_weights_semibold,
    );
  });

  testWidgets('navigates to Leads, Follow-ups, Properties and Profile', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Leads').first);
    await tester.pumpAndSettle();
    expect(find.text('Add lead'), findsOneWidget);

    await tester.tap(find.text('Follow-ups').first);
    await tester.pumpAndSettle();
    expect(find.text('No follow-ups in this view.'), findsOneWidget);

    await tester.tap(find.text('Properties').first);
    await tester.pumpAndSettle();
    expect(find.text('No properties yet.'), findsOneWidget);
    expect(find.text('Add property'), findsOneWidget);

    await tester.tap(find.text('Profile').first);
    await tester.pumpAndSettle();
    expect(find.text('Change password'), findsOneWidget);
    expect(find.text('Forgot password'), findsOneWidget);
  });

  testWidgets('sign-in form has enabled fields and a forgot-password link', (
    tester,
  ) async {
    await tester.pumpWidget(_app(initialLocation: '/sign-in'));
    await tester.pumpAndSettle();

    expect(find.text('Organisation'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);

    final fields = tester
        .widgetList<TextField>(find.byType(TextField))
        .toList();
    expect(fields, hasLength(3));
    expect(fields.where((field) => field.enabled == false), isEmpty);

    final button = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Sign in'),
    );
    expect(button.onPressed, isNotNull);
    expect(find.text('Forgot password?'), findsOneWidget);
  });
}
