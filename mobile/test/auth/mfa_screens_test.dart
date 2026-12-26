import 'dart:convert';

import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/features/auth/mfa_enrol_screen.dart';
import 'package:crm_mobile/features/auth/mfa_screen.dart';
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

ResponseBody _json(Object body, {int status = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

Map<String, dynamic> _tokenBody() => {
  'mfaRequired': false,
  'accessToken': 'access-1',
  'tokenType': 'Bearer',
  'expiresIn': 600,
  'refreshToken': 'refresh-1',
  'user': {
    'id': 'user-1',
    'email': 'admin@acme.test',
    'name': 'Asha Rao',
    'role': 'ADMIN',
    'organization': {
      'id': 'org-1',
      'name': 'Acme Realty',
      'slug': 'acme-realty',
      'timezone': 'Asia/Kolkata',
      'currency': 'INR',
    },
    'mfaEnabled': true,
    'mfaRequired': true,
    'permissions': <String>[],
  },
};

void main() {
  testWidgets('MFA challenge sends a TOTP code', (tester) async {
    RequestOptions? captured;
    final adapter = _FakeAdapter((options) async {
      captured = options;
      return _json(_tokenBody());
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dioProvider.overrideWithValue(createDio(adapter: adapter))],
        child: const MaterialApp(home: MfaScreen(mfaToken: 'tok-1')),
      ),
    );

    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();

    expect(captured?.path, '/auth/mfa/verify');
    expect(jsonDecode(jsonEncode(captured?.data)), {
      'mfaToken': 'tok-1',
      'code': '123456',
    });
  });

  testWidgets('MFA challenge can send a recovery code', (tester) async {
    RequestOptions? captured;
    final adapter = _FakeAdapter((options) async {
      captured = options;
      return _json(_tokenBody());
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dioProvider.overrideWithValue(createDio(adapter: adapter))],
        child: const MaterialApp(home: MfaScreen(mfaToken: 'tok-2')),
      ),
    );

    await tester.tap(find.text('Use a recovery code'));
    await tester.pumpAndSettle();
    expect(find.text('Recovery code'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'ABCDE12345');
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();

    expect(jsonDecode(jsonEncode(captured?.data)), {
      'mfaToken': 'tok-2',
      'recoveryCode': 'ABCDE12345',
    });
  });

  testWidgets('MFA enrolment begins, confirms and shows recovery codes', (
    tester,
  ) async {
    final calls = <RequestOptions>[];
    final adapter = _FakeAdapter((options) async {
      calls.add(options);
      final data = options.data;
      if (data is Map && data['action'] == 'begin') {
        return _json({
          'status': 'PENDING',
          'otpAuthUri':
              'otpauth://totp/Acme:admin@acme.test?secret=JBSWY3DPEHPK3PXP',
          'secret': 'JBSWY3DPEHPK3PXP',
        });
      }
      return _json({
        'status': 'ACTIVE',
        'recoveryCodes': ['AAAA111111', 'BBBB222222'],
      });
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dioProvider.overrideWithValue(createDio(adapter: adapter))],
        child: const MaterialApp(home: MfaEnrolScreen()),
      ),
    );

    await tester.enterText(find.byType(TextField), 'secret passphrase');
    await tester.tap(find.text('Start setup'));
    await tester.pumpAndSettle();

    expect(find.text('JBSWY3DPEHPK3PXP'), findsOneWidget);
    expect(calls.last.path, '/me/mfa');
    expect(jsonDecode(jsonEncode(calls.last.data)), {
      'action': 'begin',
      'currentPassword': 'secret passphrase',
    });

    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(find.text('AAAA111111'), findsOneWidget);
    expect(find.text('BBBB222222'), findsOneWidget);
    expect(jsonDecode(jsonEncode(calls.last.data)), {
      'action': 'confirm',
      'currentPassword': 'secret passphrase',
      'code': '123456',
    });
  });
}
