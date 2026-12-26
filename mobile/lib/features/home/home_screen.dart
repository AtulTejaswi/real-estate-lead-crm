import 'package:crm_mobile/core/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  List<Map<String, dynamic>> _overdue = const [];
  List<Map<String, dynamic>> _today = const [];
  List<Map<String, dynamic>> _visits = const [];
  List<Map<String, dynamic>> _notifications = const [];
  int _withoutNextAction = 0;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  List<Map<String, dynamic>> _itemsOf(Response<Map<String, dynamic>> response) {
    final data = response.data ?? const <String, dynamic>{};
    final rawItems = data['items'];
    return rawItems is List
        ? rawItems.whereType<Map<String, dynamic>>().toList(growable: false)
        : const <Map<String, dynamic>>[];
  }

  Future<void> _load() async {
    try {
      final dio = ref.read(dioProvider);
      final overdue = await dio.get<Map<String, dynamic>>(
        '/follow-ups',
        queryParameters: {'view': 'overdue', 'size': 5},
      );
      final today = await dio.get<Map<String, dynamic>>(
        '/follow-ups',
        queryParameters: {'view': 'today', 'size': 5},
      );
      final visits = await dio.get<Map<String, dynamic>>(
        '/site-visits',
        queryParameters: {
          'from': DateTime.now().toUtc().toIso8601String(),
          'size': 5,
        },
      );
      final notifications = await dio.get<Map<String, dynamic>>(
        '/notifications',
        queryParameters: {'unreadOnly': true, 'size': 5},
      );
      final leads = await dio.get<Map<String, dynamic>>(
        '/leads',
        queryParameters: {
          'hasNextFollowUp': false,
          'stageCategory': 'OPEN',
          'size': 1,
        },
      );
      final leadData = leads.data ?? const <String, dynamic>{};
      final page = leadData['page'];
      final total = page is Map<String, dynamic>
          ? (page['totalElements'] is int ? page['totalElements'] as int : 0)
          : 0;
      if (!mounted) return;
      setState(() {
        _overdue = _itemsOf(overdue);
        _today = _itemsOf(today);
        _visits = _itemsOf(visits);
        _notifications = _itemsOf(notifications);
        _withoutNextAction = total;
        _loading = false;
        _error = null;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not load your Home data.';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load your Home data.';
        _loading = false;
      });
    }
  }

  Future<void> _markRead(String id) async {
    try {
      await ref.read(dioProvider).post<dynamic>('/notifications/$id/read');
      await _load();
    } on DioException {
      if (mounted) {
        setState(() => _error = 'Could not mark the notification as read.');
      }
    }
  }

  Widget _taskList(String title, List<Map<String, dynamic>> tasks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        if (tasks.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Nothing here.'),
          )
        else
          ...tasks.map((task) {
            final lead = task['lead'];
            final leadId = lead is Map<String, dynamic> ? lead['id'] : null;
            final leadName = lead is Map<String, dynamic>
                ? '${lead['name'] ?? ''}'
                : '';
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(leadName),
              subtitle: Text('${task['type'] ?? ''} · ${task['dueAt'] ?? ''}'),
              onTap: leadId is String
                  ? () => context.push('/leads/$leadId')
                  : null,
            );
          }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Home', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              _error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text('Overdue: ${_overdue.length}')),
              Chip(label: Text('Today: ${_today.length}')),
              Chip(label: Text('Visits: ${_visits.length}')),
              Chip(label: Text('No next action: $_withoutNextAction')),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: () => context.push('/visits'),
              child: const Text('Site visits'),
            ),
          ),
          const SizedBox(height: 8),
          _taskList('Overdue', _overdue),
          _taskList('Today', _today),
          Text('Upcoming visits', style: theme.textTheme.titleMedium),
          if (_visits.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('No upcoming site visits.'),
            )
          else
            ..._visits.map((visit) {
              final lead = visit['lead'];
              final leadId = lead is Map<String, dynamic> ? lead['id'] : null;
              final leadName = lead is Map<String, dynamic>
                  ? '${lead['name'] ?? ''}'
                  : '';
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(leadName),
                subtitle: Text(
                  '${visit['location'] ?? ''} · ${visit['scheduledAt'] ?? ''}',
                ),
                onTap: leadId is String
                    ? () => context.push('/leads/$leadId')
                    : null,
              );
            }),
          Text('Notifications', style: theme.textTheme.titleMedium),
          if (_notifications.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('No unread notifications.'),
            )
          else
            ..._notifications.map((notification) {
              final id = '${notification['id'] ?? ''}';
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${notification['title'] ?? ''}'),
                subtitle: Text('${notification['body'] ?? ''}'),
                trailing: TextButton(
                  onPressed: id.isEmpty ? null : () => _markRead(id),
                  child: const Text('Mark read'),
                ),
              );
            }),
        ],
      ],
    );
  }
}
