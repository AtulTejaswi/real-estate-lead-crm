import 'dart:convert';

import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/features/leads/lead_detail_screen.dart';
import 'package:crm_mobile/features/leads/leads_screen.dart';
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

Map<String, dynamic> _leadSummary() => {
  'id': 'lead-1',
  'leadNumber': 'L-000001',
  'name': 'Ravi Kumar',
  'phone': '+919876543210',
  'email': null,
  'stage': {'id': 'stage-1', 'name': 'New', 'category': 'OPEN'},
  'source': null,
  'assignedUser': null,
  'priority': 'MEDIUM',
  'nextFollowUpAt': null,
  'doNotContact': false,
  'archivedAt': null,
  'createdAt': '2026-12-24T00:00:00Z',
  'updatedAt': '2026-12-24T00:00:00Z',
  'version': 0,
};

void main() {
  testWidgets('LeadsScreen lists leads from the API', (tester) async {
    final adapter = _FakeAdapter((options) async {
      if (options.path == '/leads') {
        return _json({
          'items': [_leadSummary()],
          'page': {
            'page': 0,
            'size': 50,
            'totalElements': 1,
            'totalPages': 1,
          },
        });
      }
      return _json({});
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dioProvider.overrideWithValue(createDio(adapter: adapter))],
        child: const MaterialApp(home: Scaffold(body: LeadsScreen())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(find.text('Add lead'), findsOneWidget);
    expect(find.textContaining('L-000001'), findsOneWidget);
  });

  testWidgets('LeadDetailScreen shows fields and timeline', (tester) async {
    final adapter = _FakeAdapter((options) async {
      if (options.path == '/leads/lead-1') {
        return _json({
          ..._leadSummary(),
          'phoneRaw': '9876543210',
          'location': 'Pune',
          'notes': 'Looking for a 2 BHK',
          'doNotContact': true,
        });
      }
      if (options.path == '/leads/lead-1/activities') {
        return _json({
          'items': [
            {
              'id': 'act-1',
              'type': 'CREATED',
              'actor': {'id': 'user-1', 'name': 'Ravi Kumar'},
              'occurredAt': '2026-12-24T00:00:00Z',
              'summary': 'Lead created',
              'details': <String, dynamic>{},
              'priorActivityId': null,
            },
          ],
          'nextCursor': null,
        });
      }
      return _json({});
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dioProvider.overrideWithValue(createDio(adapter: adapter))],
        child: const MaterialApp(
          home: LeadDetailScreen(leadId: 'lead-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(find.textContaining('Do not contact'), findsOneWidget);
    expect(find.text('Lead created'), findsOneWidget);
  });
}
