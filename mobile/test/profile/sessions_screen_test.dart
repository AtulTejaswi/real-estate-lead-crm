import 'dart:convert';

import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/features/profile/sessions_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _SessionsAdapter implements HttpClientAdapter {
  final List<String> deletedPaths = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/me/sessions' && options.method == 'GET') {
      return ResponseBody.fromString(
        jsonEncode([
          {
            'id': 'session-1',
            'deviceName': 'Office laptop',
            'userAgent': 'Chrome on Windows',
            'ip': '10.0.0.5',
            'createdAt': '2026-12-29T09:00:00Z',
            'lastUsedAt': '2026-12-29T09:30:00Z',
            'expiresAt': '2027-01-28T09:00:00Z',
            'current': true,
          },
          {
            'id': 'session-2',
            'deviceName': 'Old phone',
            'userAgent': 'CRM Mobile',
            'ip': '10.0.0.8',
            'createdAt': '2026-12-20T09:00:00Z',
            'lastUsedAt': '2026-12-28T09:00:00Z',
            'expiresAt': '2027-01-19T09:00:00Z',
            'current': false,
          },
        ]),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    if (options.path == '/me/sessions/session-2' &&
        options.method == 'DELETE') {
      deletedPaths.add(options.path);
      return ResponseBody.fromString('', 204);
    }
    return ResponseBody.fromString(
      jsonEncode(<String, dynamic>{}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  testWidgets('lists sessions and signs out one device', (tester) async {
    final adapter = _SessionsAdapter();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dioProvider.overrideWithValue(
            createDio(baseUrl: 'http://test/api/v1', adapter: adapter),
          ),
        ],
        child: const MaterialApp(home: SessionsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Devices and sessions'), findsOneWidget);
    expect(find.text('Office laptop'), findsOneWidget);
    expect(find.text('Old phone'), findsOneWidget);
    expect(find.textContaining('This device'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(adapter.deletedPaths, ['/me/sessions/session-2']);
    expect(find.text('Old phone'), findsNothing);
    expect(find.text('Office laptop'), findsOneWidget);
  });
}
