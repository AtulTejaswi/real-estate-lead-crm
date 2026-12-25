import 'dart:convert';

import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/features/followups/followups_screen.dart';
import 'package:crm_mobile/features/visits/visits_screen.dart';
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

Map<String, dynamic> _task(String id, {String status = 'OPEN'}) => {
  'id': id,
  'lead': {'id': 'lead-1', 'name': 'Ravi Kumar', 'leadNumber': 'L-000001'},
  'assignee': {'id': 'agent-1', 'name': 'Ravi Kumar'},
  'type': 'CALL',
  'dueAt': '2026-12-25T10:00:00Z',
  'status': status,
  'notes': null,
  'outcome': null,
  'completedAt': null,
  'completedBy': null,
  'cancelledReason': null,
  'createdAt': '2026-12-24T00:00:00Z',
  'updatedAt': '2026-12-24T00:00:00Z',
  'version': 0,
};

Map<String, dynamic> _visit(String id, {String status = 'SCHEDULED'}) => {
  'id': id,
  'lead': {'id': 'lead-1', 'name': 'Ravi Kumar', 'leadNumber': 'L-000001'},
  'property': null,
  'agent': {'id': 'agent-1', 'name': 'Ravi Kumar'},
  'scheduledAt': '2026-12-26T10:00:00Z',
  'location': 'Pune site',
  'status': status,
  'notes': null,
  'feedback': null,
  'outcomeAt': null,
  'createdAt': '2026-12-24T00:00:00Z',
  'updatedAt': '2026-12-24T00:00:00Z',
  'version': 0,
};

void main() {
  testWidgets('FollowUpsScreen lists views and completes a task', (
    tester,
  ) async {
    RequestOptions? completeRequest;
    final adapter = _FakeAdapter((options) async {
      if (options.path == '/follow-ups' && options.method == 'GET') {
        final view = options.queryParameters['view'];
        return _json({
          'items': [_task(view == 'overdue' ? 'task-overdue' : 'task-1')],
          'page': {
            'page': 0,
            'size': 50,
            'totalElements': 1,
            'totalPages': 1,
          },
        });
      }
      if (options.path == '/follow-ups/task-1/complete') {
        completeRequest = options;
        return _json({
          'task': _task('task-1', status: 'COMPLETED'),
          'nextTask': _task('task-2'),
        });
      }
      return _json({});
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dioProvider.overrideWithValue(createDio(adapter: adapter))],
        child: const MaterialApp(home: Scaffold(body: FollowUpsScreen())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);

    await tester.tap(find.text('Overdue'));
    await tester.pumpAndSettle();
    expect(find.text('Ravi Kumar'), findsOneWidget);

    await tester.tap(find.byTooltip('Complete'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Outcome'),
      'Connected',
    );
    await tester.tap(find.text('Complete'));
    await tester.pumpAndSettle();

    expect(completeRequest, isNotNull);
    expect(completeRequest!.headers['If-Match'], '"0"');
    expect(find.textContaining('Completed.'), findsOneWidget);
  });

  testWidgets('VisitsScreen lists visits and records an outcome', (
    tester,
  ) async {
    RequestOptions? outcomeRequest;
    final adapter = _FakeAdapter((options) async {
      if (options.path == '/site-visits' && options.method == 'GET') {
        return _json({
          'items': [_visit('visit-1')],
          'page': {
            'page': 0,
            'size': 50,
            'totalElements': 1,
            'totalPages': 1,
          },
        });
      }
      if (options.path == '/me') {
        return _json({'id': 'agent-1', 'name': 'Ravi Kumar'});
      }
      if (options.path == '/site-visits/visit-1/outcome') {
        outcomeRequest = options;
        return _json(_visit('visit-1', status: 'COMPLETED'));
      }
      return _json({});
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dioProvider.overrideWithValue(createDio(adapter: adapter))],
        child: const MaterialApp(home: VisitsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pune site'), findsNothing);
    expect(find.textContaining('Pune site'), findsOneWidget);

    await tester.tap(find.text('Outcome'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Feedback'),
      'Liked the flat',
    );
    await tester.tap(find.text('Save outcome'));
    await tester.pumpAndSettle();

    expect(outcomeRequest, isNotNull);
    expect(outcomeRequest!.headers['If-Match'], '"0"');
    final data = outcomeRequest!.data as Map<String, dynamic>;
    expect(data['outcome'], 'COMPLETED');
    expect(data['feedback'], 'Liked the flat');
    expect(find.text('Visit outcome recorded.'), findsOneWidget);
  });
}
