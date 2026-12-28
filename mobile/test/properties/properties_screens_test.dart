import 'dart:convert';

import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/core/router/app_router.dart';
import 'package:crm_mobile/features/auth/auth_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crm_mobile/features/properties/attachment_actions.dart';
import 'package:crm_mobile/features/properties/properties_screen.dart';
import 'package:crm_mobile/features/properties/property_detail_screen.dart';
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

class _FakePicker implements AttachmentFilePicker {
  _FakePicker(this.result);

  final PickedAttachment? result;

  @override
  Future<PickedAttachment?> pick() async => result;
}

class _FakeOpener implements AttachmentUrlOpener {
  final List<String> urls = [];

  @override
  Future<bool> open(String url) async {
    urls.add(url);
    return true;
  }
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

Map<String, dynamic> _property({
  String name = 'Pune Heights',
  String status = 'PLANNED',
  int version = 0,
}) {
  return {
    'id': 'prop-1',
    'name': name,
    'propertyType': null,
    'location': 'Baner, Pune',
    'priceMin': 5000000,
    'priceMax': 7000000,
    'currency': 'INR',
    'status': status,
    'reraRegistrationNumber': null,
    'notes': 'Corner flat',
    'linkedLeads': [
      {'id': 'lead-1', 'leadNumber': 'L-000001', 'name': 'Ravi Kumar'},
    ],
    'archivedAt': null,
    'createdAt': '2026-12-24T00:00:00Z',
    'updatedAt': '2026-12-24T00:00:00Z',
    'version': version,
  };
}

Map<String, dynamic> _page(List<Map<String, dynamic>> items) => {
  'items': items,
  'page': {
    'page': 0,
    'size': 50,
    'totalElements': items.length,
    'totalPages': items.isEmpty ? 0 : 1,
  },
};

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

  testWidgets('PropertiesScreen lists properties from the API', (tester) async {
    final adapter = _FakeAdapter((options) async {
      if (options.path == '/properties') {
        return _json(_page([_property()]));
      }
      return _json({});
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dioProvider.overrideWithValue(createDio(adapter: adapter))],
        child: const MaterialApp(home: Scaffold(body: PropertiesScreen())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pune Heights'), findsOneWidget);
    expect(find.textContaining('PLANNED'), findsOneWidget);
    expect(find.textContaining('Baner, Pune'), findsOneWidget);
    expect(find.textContaining('1 linked leads'), findsOneWidget);
    expect(find.text('Add property'), findsOneWidget);
  });

  testWidgets('PropertiesScreen opens the add form and creates a property', (
    tester,
  ) async {
    RequestOptions? createRequest;
    final adapter = _FakeAdapter((options) async {
      if (options.path == '/properties' && options.method == 'GET') {
        return _json(_page([_property()]));
      }
      if (options.path == '/properties' && options.method == 'POST') {
        createRequest = options;
        return _json(_property(name: 'New Towers'), status: 201);
      }
      return _json({});
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dioProvider.overrideWithValue(createDio(adapter: adapter))],
        child: MaterialApp.router(
          routerConfig: createAppRouter(initialLocation: '/properties'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pune Heights'), findsOneWidget);

    await tester.tap(find.text('Add property'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Name'),
      'New Towers',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Location'), 'Wakad');
    await tester.enterText(
      find.widgetWithText(TextField, 'Price min'),
      '4000000',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Price max'),
      '6000000',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Notes'),
      'New launch',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create property'));
    await tester.pumpAndSettle();

    expect(createRequest, isNotNull);
    final data = createRequest!.data as Map<String, dynamic>;
    expect(data['name'], 'New Towers');
    expect(data['location'], 'Wakad');
    expect(data['status'], 'PLANNED');
    expect(data['priceMin'], 4000000);
    expect(data['priceMax'], 6000000);
    expect(data['currency'], 'INR');
    expect(data['notes'], 'New launch');
    expect(find.text('Pune Heights'), findsOneWidget);
  });

  testWidgets('PropertyDetailScreen edits a property and saves with If-Match', (
    tester,
  ) async {
    RequestOptions? patchRequest;
    var name = 'Pune Heights';
    var status = 'PLANNED';
    var version = 0;
    final adapter = _FakeAdapter((options) async {
      if (options.path == '/properties/prop-1' && options.method == 'GET') {
        return _json(_property(name: name, status: status, version: version));
      }
      if (options.path == '/properties/prop-1' && options.method == 'PATCH') {
        patchRequest = options;
        final data = options.data as Map<String, dynamic>;
        name = '${data['name']}';
        status = '${data['status']}';
        version = 1;
        return _json(_property(name: name, status: status, version: version));
      }
      return _json({});
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dioProvider.overrideWithValue(createDio(adapter: adapter))],
        child: MaterialApp.router(
          routerConfig: createAppRouter(initialLocation: '/properties/prop-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pune Heights'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit property'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Name'),
      'Pune Heights Updated',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save property'));
    await tester.pumpAndSettle();

    expect(patchRequest, isNotNull);
    expect(patchRequest!.headers['If-Match'], '"0"');
    final data = patchRequest!.data as Map<String, dynamic>;
    expect(data['name'], 'Pune Heights Updated');
    expect(data['status'], 'PLANNED');
    expect(data['priceMin'], 5000000);
    expect(find.text('Pune Heights Updated'), findsOneWidget);
  });

  testWidgets(
    'PropertyDetailScreen uploads, downloads and deletes an attachment',
    (tester) async {
      RequestOptions? uploadRequest;
      RequestOptions? downloadRequest;
      RequestOptions? deleteRequest;
      final picker = _FakePicker(
        PickedAttachment(
          fileName: 'brochure.pdf',
          bytes: utf8.encode('%PDF-1.4 test'),
        ),
      );
      final opener = _FakeOpener();
      final adapter = _FakeAdapter((options) async {
        if (options.path == '/properties/prop-1') {
          return _json(_property());
        }
        if (options.path == '/attachments' && options.method == 'POST') {
          uploadRequest = options;
          return _json({
            'id': 'att-1',
            'parentType': 'PROPERTY',
            'parentId': 'prop-1',
            'fileName': 'brochure.pdf',
            'contentType': 'application/pdf',
            'sizeBytes': 14,
            'scanStatus': 'CLEAN',
            'createdAt': '2026-12-24T00:00:00Z',
          }, status: 201);
        }
        if (options.path == '/attachments/att-1/download-url') {
          downloadRequest = options;
          return _json({
            'url': 'http://localhost:8080/api/v1/attachments/att-1/download-url?org=o&expires=1&signature=s',
            'expiresAt': '2026-12-24T00:15:00Z',
          });
        }
        if (options.path == '/attachments/att-1' &&
            options.method == 'DELETE') {
          deleteRequest = options;
          return _json({});
        }
        return _json({});
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            dioProvider.overrideWithValue(createDio(adapter: adapter)),
            attachmentFilePickerProvider.overrideWithValue(picker),
            attachmentUrlOpenerProvider.overrideWithValue(opener),
          ],
          child: const MaterialApp(
            home: PropertyDetailScreen(propertyId: 'prop-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pune Heights'), findsOneWidget);
      expect(find.text('Status: PLANNED'), findsOneWidget);
      expect(find.text('Location: Baner, Pune'), findsOneWidget);
      expect(find.text('L-000001 Ravi Kumar'), findsOneWidget);
      expect(
        find.text('No attachments uploaded in this session.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Upload attachment'));
      await tester.pumpAndSettle();
      expect(uploadRequest, isNotNull);
      final form = uploadRequest!.data as FormData;
      expect(
        form.fields.firstWhere((entry) => entry.key == 'parentType').value,
        'PROPERTY',
      );
      expect(
        form.fields.firstWhere((entry) => entry.key == 'parentId').value,
        'prop-1',
      );
      expect(form.files.single.key, 'file');
      expect(form.files.single.value.filename, 'brochure.pdf');
      expect(
        (uploadRequest!.headers['Idempotency-Key'] as String).length,
        greaterThanOrEqualTo(16),
      );
      expect(find.text('brochure.pdf'), findsOneWidget);
      expect(find.textContaining('application/pdf'), findsOneWidget);
      expect(find.text('Attachment uploaded.'), findsOneWidget);

      await tester.tap(find.text('Download'));
      await tester.pumpAndSettle();
      expect(downloadRequest!.path, '/attachments/att-1/download-url');
      expect(opener.urls, [
        'http://localhost:8080/api/v1/attachments/att-1/download-url?org=o&expires=1&signature=s',
      ]);
      expect(find.text('Download link opened.'), findsOneWidget);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(deleteRequest!.path, '/attachments/att-1');
      expect(deleteRequest!.method, 'DELETE');
      expect(find.text('brochure.pdf'), findsNothing);
      expect(find.text('Attachment deleted.'), findsOneWidget);
      expect(
        find.text('No attachments uploaded in this session.'),
        findsOneWidget,
      );
    },
  );
}
