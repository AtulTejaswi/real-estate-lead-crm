import 'dart:convert';

import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/features/auth/forgot_password_screen.dart';
import 'package:crm_mobile/features/profile/change_password_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

void main() {
  testWidgets('forgot password shows the same message after a request', (
    tester,
  ) async {
    RequestOptions? captured;
    final adapter = _FakeAdapter((options) async {
      captured = options;
      return ResponseBody.fromString('', 202);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dioProvider.overrideWithValue(createDio(adapter: adapter))],
        child: const MaterialApp(home: ForgotPasswordScreen()),
      ),
    );

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), 'acme-realty');
    await tester.enterText(fields.at(1), 'agent@acme.test');
    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();

    expect(
      find.text('If an account exists, we sent instructions.'),
      findsOneWidget,
    );
    expect(captured?.path, '/auth/password/forgot');
    expect(jsonDecode(jsonEncode(captured?.data)), {
      'organizationSlug': 'acme-realty',
      'email': 'agent@acme.test',
    });
  });

  testWidgets('change password rejects a password that is too short', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: ChangePasswordScreen())),
    );

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(3));
    await tester.enterText(fields.at(0), 'old password');
    await tester.enterText(fields.at(1), 'short');
    await tester.enterText(fields.at(2), 'short');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Change password'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('between 12 and 128 characters'),
      findsOneWidget,
    );
  });

  testWidgets('change password rejects mismatched confirmation', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: ChangePasswordScreen())),
    );

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'old password');
    await tester.enterText(fields.at(1), 'another long unique passphrase 77');
    await tester.enterText(fields.at(2), 'another long unique passphrase 88');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Change password'));
    await tester.pumpAndSettle();

    expect(find.text('Passwords do not match.'), findsOneWidget);
  });
}
