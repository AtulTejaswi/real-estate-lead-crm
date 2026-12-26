import 'dart:convert';

import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/features/help/help_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _HelpAdapter implements HttpClientAdapter {
  final List<String> postedPaths = [];
  final List<Object?> postedBodies = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/app-config') {
      return ResponseBody.fromString(
        jsonEncode({
          'platform': 'ANDROID',
          'minimumSupportedVersion': '0.1.0',
          'latestVersion': '0.2.0',
          'updateRequired': true,
          'updateMessage': 'Please update the app.',
          'supportContact': 'help@acme.test',
          'helpUrl': 'https://help.acme.test',
        }),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    if (options.path == '/me/deletion-request' && options.method == 'POST') {
      postedPaths.add(options.path);
      postedBodies.add(options.data);
      return ResponseBody.fromString('', 202);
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
  testWidgets('shows onboarding, update notice and sends a deletion request', (
    tester,
  ) async {
    final adapter = _HelpAdapter();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [dioProvider.overrideWithValue(createDio(adapter: adapter))],
        child: const MaterialApp(home: HelpScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Getting started'), findsOneWidget);
    expect(find.text(onboardingSteps.first), findsOneWidget);
    expect(find.text('Please update the app.'), findsOneWidget);
    expect(find.textContaining('help@acme.test'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'No longer needed');
    await tester.scrollUntilVisible(
      find.text('Request account deletion'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Request account deletion'));
    await tester.pumpAndSettle();

    expect(adapter.postedPaths, ['/me/deletion-request']);
    expect(adapter.postedBodies.single, {'reason': 'No longer needed'});
    expect(
      find.text('Your deletion request was sent to an Admin.'),
      findsOneWidget,
    );
  });
}
