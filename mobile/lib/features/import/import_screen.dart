import 'dart:convert';
import 'dart:math';

import 'package:crm_mobile/core/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  final _csvController = TextEditingController();
  String _duplicateStrategy = 'SKIP';
  bool _busy = false;
  String? _error;
  String? _notice;
  String? _importId;
  Map<String, dynamic>? _status;
  String? _errorFileId;

  @override
  void dispose() {
    _csvController.dispose();
    super.dispose();
  }

  Future<void> _upload() async {
    if (_csvController.text.trim().isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
      _status = null;
      _errorFileId = null;
    });
    try {
      final bytes = utf8.encode(_csvController.text);
      final key = 'import-${Random().nextInt(1 << 30)}';
      final form = FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: 'leads.csv'),
        'duplicateStrategy': _duplicateStrategy,
      });
      final response = await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/imports',
            data: form,
            options: Options(headers: {'Idempotency-Key': key}),
          );
      final data = response.data ?? const <String, dynamic>{};
      _importId = data['id']?.toString();
      if (_importId == null) throw Exception('no id');
      // Validate.
      await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>('/imports/$_importId/validate');
      // Commit.
      await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>('/imports/$_importId/commit');
      // Poll.
      for (var i = 0; i < 300; i++) {
        await Future<void>.delayed(const Duration(seconds: 1));
        final poll = await ref
            .read(dioProvider)
            .get<Map<String, dynamic>>('/imports/$_importId');
        _status = poll.data;
        if (mounted) setState(() {});
        final st = _status?['status']?.toString();
        if (st == 'COMPLETED' || st == 'FAILED') {
          _errorFileId = _status?['errorFileId']?.toString();
          if (st == 'FAILED') {
            _error = _status?['failureReason']?.toString() ?? 'Import failed.';
          } else {
            _notice = 'Import complete.';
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
        _error = problem.detail.isNotEmpty ? problem.detail : 'Import failed.';
        _busy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Import failed.';
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Import leads')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _csvController,
            maxLines: 8,
            decoration: const InputDecoration(
              labelText: 'Paste CSV content',
              hintText: 'name,phone,email\n...',
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _duplicateStrategy,
            decoration: const InputDecoration(labelText: 'Duplicate strategy'),
            items: const [
              DropdownMenuItem(value: 'SKIP', child: Text('Skip duplicates')),
              DropdownMenuItem(value: 'MERGE', child: Text('Merge duplicates')),
              DropdownMenuItem(
                value: 'IMPORT_ANYWAY',
                child: Text('Import anyway'),
              ),
            ],
            onChanged: (v) =>
                setState(() => _duplicateStrategy = v ?? _duplicateStrategy),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _upload,
            child: Text(_busy ? 'Importing…' : 'Upload & import'),
          ),
          if (_status != null) ...[
            const SizedBox(height: 12),
            Text('Status: ${_status?['status']}'),
            Text(
              'Imported: ${_status?['importedRows']} / ${_status?['totalRows']}',
            ),
            Text('Errors: ${_status?['errorRows']}'),
          ],
          if (_errorFileId != null) ...[
            const SizedBox(height: 8),
            SelectableText('Error file id: $_errorFileId'),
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
        ],
      ),
    );
  }
}
