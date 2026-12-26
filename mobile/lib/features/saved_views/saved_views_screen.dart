import 'package:crm_mobile/core/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SavedViewsScreen extends ConsumerStatefulWidget {
  const SavedViewsScreen({super.key});

  @override
  ConsumerState<SavedViewsScreen> createState() => _SavedViewsScreenState();
}

class _SavedViewsScreenState extends ConsumerState<SavedViewsScreen> {
  List<Map<String, dynamic>> _views = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;
  final _nameController = TextEditingController();
  String _resource = 'LEADS';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await ref
          .read(dioProvider)
          .get<Map<String, dynamic>>('/saved-views');
      final data = response.data ?? const <String, dynamic>{};
      final raw = data['items'] ?? data;
      final items = raw is List
          ? raw.whereType<Map<String, dynamic>>().toList(growable: false)
          : const <Map<String, dynamic>>[];
      if (!mounted) return;
      setState(() {
        _views = items;
        _loading = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not load saved views.';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load saved views.';
        _loading = false;
      });
    }
  }

  Future<void> _create() async {
    if (_nameController.text.trim().isEmpty) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/saved-views',
            data: {
              'name': _nameController.text.trim(),
              'resource': _resource,
              'filters': <String, dynamic>{},
            },
          );
      _nameController.clear();
      await _load();
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(
        () => _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not create view.',
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not create view.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(String id) async {
    try {
      await ref.read(dioProvider).delete('/saved-views/$id');
      await _load();
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(
        () => _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not delete view.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Saved views')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'New view name'),
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: _resource,
                items: const [
                  DropdownMenuItem(value: 'LEADS', child: Text('Leads')),
                  DropdownMenuItem(
                    value: 'FOLLOW_UPS',
                    child: Text('Follow-ups'),
                  ),
                  DropdownMenuItem(value: 'SITE_VISITS', child: Text('Visits')),
                ],
                onChanged: (v) => setState(() => _resource = v ?? _resource),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _busy ? null : _create,
                child: Text(_busy ? '…' : 'Add'),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          ],
          const SizedBox(height: 16),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_views.isEmpty)
            const Text('No saved views yet.')
          else
            for (final v in _views)
              ListTile(
                title: Text(v['name']?.toString() ?? ''),
                subtitle: Text(v['resource']?.toString() ?? ''),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(v['id']?.toString() ?? ''),
                ),
              ),
        ],
      ),
    );
  }
}
