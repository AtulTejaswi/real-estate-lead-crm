import 'dart:math';

import 'package:crm_mobile/core/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class BulkActionsScreen extends ConsumerStatefulWidget {
  const BulkActionsScreen({super.key});

  @override
  ConsumerState<BulkActionsScreen> createState() => _BulkActionsScreenState();
}

class _BulkActionsScreenState extends ConsumerState<BulkActionsScreen> {
  final _leadIdsController = TextEditingController();
  final _assigneeController = TextEditingController();
  final _stageController = TextEditingController();
  final _tagController = TextEditingController();
  String _action = 'ASSIGN';
  bool _busy = false;
  String? _error;
  String? _notice;
  List<Map<String, dynamic>> _results = const [];

  @override
  void dispose() {
    _leadIdsController.dispose();
    _assigneeController.dispose();
    _stageController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  List<String> _ids() => _leadIdsController.text
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList(growable: false);

  Future<void> _run() async {
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
      _results = const [];
    });
    try {
      final body = <String, dynamic>{'action': _action, 'leadIds': _ids()};
      switch (_action) {
        case 'ASSIGN':
          body['assigneeId'] = _assigneeController.text.trim().isEmpty
              ? null
              : _assigneeController.text.trim();
          break;
        case 'CHANGE_STAGE':
          body['stageId'] = _stageController.text.trim();
          break;
        case 'ADD_TAGS':
        case 'REMOVE_TAGS':
          body['tagIds'] = _tagController.text
              .split(',')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList(growable: false);
          break;
      }
      final key = 'bulk-${Random().nextInt(1 << 30)}';
      final response = await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/leads/bulk',
            data: body,
            options: Options(headers: {'Idempotency-Key': key}),
          );
      final data = response.data ?? const <String, dynamic>{};
      final raw = data['results'];
      final items = raw is List
          ? raw.whereType<Map<String, dynamic>>().toList(growable: false)
          : const <Map<String, dynamic>>[];
      if (!mounted) return;
      setState(() {
        _results = items;
        _notice =
            'Done: ${data['succeeded']} succeeded, ${data['failed']} failed.';
        _busy = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Bulk action failed.';
        _busy = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Bulk action failed.';
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Bulk actions')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Lead IDs (comma separated)', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          TextField(
            controller: _leadIdsController,
            decoration: const InputDecoration(hintText: 'uuid, uuid'),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _action,
            decoration: const InputDecoration(labelText: 'Action'),
            items: const [
              DropdownMenuItem(value: 'ASSIGN', child: Text('Assign')),
              DropdownMenuItem(
                value: 'CHANGE_STAGE',
                child: Text('Change stage'),
              ),
              DropdownMenuItem(value: 'ADD_TAGS', child: Text('Add tags')),
              DropdownMenuItem(
                value: 'REMOVE_TAGS',
                child: Text('Remove tags'),
              ),
            ],
            onChanged: (v) => setState(() => _action = v ?? _action),
          ),
          const SizedBox(height: 16),
          if (_action == 'ASSIGN')
            TextField(
              controller: _assigneeController,
              decoration: const InputDecoration(
                labelText: 'Assignee user ID (blank to unassign)',
              ),
            ),
          if (_action == 'CHANGE_STAGE')
            TextField(
              controller: _stageController,
              decoration: const InputDecoration(labelText: 'Stage ID'),
            ),
          if (_action == 'ADD_TAGS' || _action == 'REMOVE_TAGS')
            TextField(
              controller: _tagController,
              decoration: const InputDecoration(
                labelText: 'Tag IDs (comma separated)',
              ),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _run,
            child: Text(_busy ? 'Running…' : 'Run'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          ],
          if (_notice != null) ...[
            const SizedBox(height: 12),
            Text(_notice!, style: TextStyle(color: theme.colorScheme.primary)),
          ],
          if (_results.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Results', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final r in _results)
              ListTile(
                title: Text(r['leadId']?.toString() ?? ''),
                subtitle: Text('${r['status']} ${r['code'] ?? ''}'),
              ),
          ],
        ],
      ),
    );
  }
}
