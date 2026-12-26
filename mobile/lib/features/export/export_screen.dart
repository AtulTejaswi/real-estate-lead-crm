import 'dart:math';

import 'package:crm_mobile/core/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  String _resource = 'LEADS';
  bool _busy = false;
  String? _error;
  String? _notice;
  String? _downloadUrl;
  String? _status;

  Future<void> _request() async {
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
      _downloadUrl = null;
      _status = 'QUEUED';
    });
    try {
      final key = 'export-${Random().nextInt(1 << 30)}';
      final response = await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/exports',
            data: {'resource': _resource, 'filters': <String, dynamic>{}},
            options: Options(headers: {'Idempotency-Key': key}),
          );
      final data = response.data ?? const <String, dynamic>{};
      final id = data['id']?.toString();
      if (id == null) throw Exception('no id');
      // Poll until the job finishes.
      for (var i = 0; i < 120; i++) {
        await Future<void>.delayed(const Duration(seconds: 1));
        final poll = await ref
            .read(dioProvider)
            .get<Map<String, dynamic>>('/exports/$id');
        final d = poll.data ?? const <String, dynamic>{};
        _status = d['status']?.toString();
        if (mounted) setState(() {});
        if (_status == 'COMPLETED' || _status == 'FAILED') {
          _downloadUrl = d['downloadUrl']?.toString();
          if (_status == 'FAILED') {
            _error = d['failureReason']?.toString() ?? 'Export failed.';
          } else {
            _notice = 'Export ready.';
          }
          break;
        }
      }
      if (!mounted) return;
      setState(() => _busy = false);
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty ? problem.detail : 'Export failed.';
        _busy = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Export failed.';
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Export')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _resource,
            decoration: const InputDecoration(labelText: 'Resource'),
            items: const [
              DropdownMenuItem(value: 'LEADS', child: Text('Leads')),
              DropdownMenuItem(value: 'FOLLOW_UPS', child: Text('Follow-ups')),
              DropdownMenuItem(
                value: 'SITE_VISITS',
                child: Text('Site visits'),
              ),
            ],
            onChanged: (v) => setState(() => _resource = v ?? _resource),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _request,
            child: Text(_busy ? 'Exporting…' : 'Request export'),
          ),
          if (_status != null) ...[
            const SizedBox(height: 12),
            Text('Status: $_status'),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (_notice != null) ...[
            const SizedBox(height: 12),
            Text(
              _notice!,
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
          ],
          if (_downloadUrl != null) ...[
            const SizedBox(height: 12),
            SelectableText(_downloadUrl!),
          ],
        ],
      ),
    );
  }
}
