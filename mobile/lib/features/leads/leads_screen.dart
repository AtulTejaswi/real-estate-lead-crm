import 'package:crm_mobile/core/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class LeadsScreen extends ConsumerStatefulWidget {
  const LeadsScreen({super.key});

  @override
  ConsumerState<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends ConsumerState<LeadsScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _leads = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final query = _searchController.text.trim();
      final response = await ref
          .read(dioProvider)
          .get<Map<String, dynamic>>(
            '/leads',
            queryParameters: {'size': 50, if (query.isNotEmpty) 'q': query},
          );
      final data = response.data ?? const <String, dynamic>{};
      final rawItems = data['items'];
      final items = rawItems is List
          ? rawItems.whereType<Map<String, dynamic>>().toList(growable: false)
          : const <Map<String, dynamic>>[];
      if (!mounted) return;
      setState(() {
        _leads = items;
        _loading = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not load leads.';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load leads.';
        _loading = false;
      });
    }
  }

  Future<void> _openCreate() async {
    final changed = await context.push<bool>('/leads/new');
    if (changed == true) {
      await _load();
    }
  }

  Future<void> _openDetail(String id) async {
    final changed = await context.push<bool>('/leads/$id');
    if (changed == true) {
      await _load();
    }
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
                child: Text('Leads', style: theme.textTheme.headlineSmall),
              ),
              FilledButton.icon(
                onPressed: _openCreate,
                icon: const Icon(Icons.add),
                label: const Text('Add lead'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(labelText: 'Search leads'),
                  onSubmitted: (_) => _load(),
                ),
              ),
              IconButton(
                tooltip: 'Search',
                icon: const Icon(Icons.search),
                onPressed: _load,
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
              : _leads.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('No leads yet.'),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: _openCreate,
                        child: const Text('Add the first lead'),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _leads.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final lead = _leads[index];
                    final stage = lead['stage'];
                    final stageName = stage is Map<String, dynamic>
                        ? stage['name']
                        : null;
                    final assigned = lead['assignedUser'];
                    final assignedName = assigned is Map<String, dynamic>
                        ? assigned['name']
                        : null;
                    final parts = <String>[
                      if (lead['leadNumber'] != null) '${lead['leadNumber']}',
                      if (stageName != null) '$stageName',
                      if (assignedName != null) '$assignedName',
                    ];
                    return ListTile(
                      title: Text('${lead['name'] ?? ''}'),
                      subtitle: Text(parts.join(' · ')),
                      trailing: lead['doNotContact'] == true
                          ? const Tooltip(
                              message: 'Do not contact',
                              child: Icon(Icons.block),
                            )
                          : null,
                      onTap: () => _openDetail('${lead['id']}'),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
