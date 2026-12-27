import 'package:crm_mobile/core/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class PropertiesScreen extends ConsumerStatefulWidget {
  const PropertiesScreen({super.key});

  @override
  ConsumerState<PropertiesScreen> createState() => _PropertiesScreenState();
}

class _PropertiesScreenState extends ConsumerState<PropertiesScreen> {
  List<Map<String, dynamic>> _properties = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await ref
          .read(dioProvider)
          .get<Map<String, dynamic>>(
            '/properties',
            queryParameters: {'size': 50, 'includeArchived': true},
          );
      final data = response.data ?? const <String, dynamic>{};
      final rawItems = data['items'];
      final items = rawItems is List
          ? rawItems.whereType<Map<String, dynamic>>().toList(growable: false)
          : const <Map<String, dynamic>>[];
      if (!mounted) return;
      setState(() {
        _properties = items;
        _loading = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not load properties.';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load properties.';
        _loading = false;
      });
    }
  }

  Future<void> _openCreate() async {
    final changed = await context.push<bool>('/properties/new');
    if (changed == true) {
      await _load();
    }
  }

  Future<void> _openDetail(String id) async {
    final changed = await context.push<bool>('/properties/$id');
    if (changed == true) {
      await _load();
    }
  }

  String _priceLabel(Map<String, dynamic> property) {
    final min = property['priceMin'];
    final max = property['priceMax'];
    final currency = property['currency'] ?? 'INR';
    if (min == null && max == null) return '$currency';
    if (min != null && max != null) return '$currency $min – $max';
    return '$currency ${min ?? max}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text('Properties', style: theme.textTheme.headlineSmall),
              ),
              IconButton(
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh),
                onPressed: _loading ? null : _load,
              ),
              FilledButton.icon(
                onPressed: _openCreate,
                icon: const Icon(Icons.add),
                label: const Text('Add property'),
              ),
            ],
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              _error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _properties.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('No properties yet.'),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: _openCreate,
                        child: const Text('Add the first property'),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _properties.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final property = _properties[index];
                    final archived = property['archivedAt'] != null;
                    final linked = property['linkedLeads'];
                    final leadCount = linked is List ? linked.length : 0;
                    final parts = <String>[
                      '${property['status'] ?? ''}',
                      if (archived) 'Archived',
                      if (property['location'] != null)
                        '${property['location']}',
                      _priceLabel(property),
                      '$leadCount linked leads',
                    ];
                    return ListTile(
                      title: Text('${property['name'] ?? ''}'),
                      subtitle: Text(parts.join(' · ')),
                      trailing: archived
                          ? const Tooltip(
                              message: 'Archived',
                              child: Icon(Icons.archive),
                            )
                          : null,
                      onTap: () => _openDetail('${property['id']}'),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
