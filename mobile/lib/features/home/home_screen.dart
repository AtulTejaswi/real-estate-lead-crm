import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/core/theme/tokens.dart';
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

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    final list = parts.toList();
    if (list.length == 1) {
      final first = list.first;
      return first.substring(0, first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${list.first[0]}${list[1][0]}'.toUpperCase();
  }

  List<Widget> _withDividers(List<Widget> rows) {
    final out = <Widget>[];
    for (var i = 0; i < rows.length; i++) {
      if (i > 0) {
        out.add(
          const Divider(height: 1, color: DesignTokens.color_surface_border),
        );
      }
      out.add(rows[i]);
    }
    return out;
  }

  Widget _statCard({
    required IconData icon,
    required String label,
    required String hint,
    required Color tint,
    required Color ink,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DesignTokens.color_surface_card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DesignTokens.color_surface_border),
        boxShadow: [
          BoxShadow(
            color: DesignTokens.color_primary_900.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: ink, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: DesignTokens.color_text_primary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  hint,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.35,
                    color: DesignTokens.color_text_tertiary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _panel({
    required String title,
    required int count,
    required Widget child,
    bool urgent = false,
  }) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      decoration: BoxDecoration(
        color: DesignTokens.color_surface_card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: urgent
              ? DesignTokens.color_semantic_danger_border
              : DesignTokens.color_surface_border,
        ),
        boxShadow: [
          BoxShadow(
            color: DesignTokens.color_primary_900.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: urgent
                      ? DesignTokens.color_semantic_danger_bg
                      : DesignTokens.color_surface_sunken,
                  borderRadius: BorderRadius.circular(DesignTokens.radius_pill),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: urgent
                        ? DesignTokens.color_semantic_danger_fg
                        : DesignTokens.color_text_secondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }

  Widget _emptyLine(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          color: DesignTokens.color_text_tertiary,
        ),
      ),
    );
  }

  Widget _typePill(String type, {required bool urgent}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: urgent
            ? DesignTokens.color_semantic_danger_bg
            : DesignTokens.color_accent_50,
        borderRadius: BorderRadius.circular(DesignTokens.radius_pill),
      ),
      child: Text(
        type,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: urgent
              ? DesignTokens.color_semantic_danger_fg
              : DesignTokens.color_accent_700,
        ),
      ),
    );
  }

  Widget _taskRow(Map<String, dynamic> task, {required bool urgent}) {
    final lead = task['lead'];
    final leadId = lead is Map<String, dynamic> ? lead['id'] : null;
    final leadName = lead is Map<String, dynamic>
        ? '${lead['name'] ?? ''}'
        : '';
    final type = '${task['type'] ?? ''}';
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: leadId is String ? () => context.push('/leads/$leadId') : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: DesignTokens.color_primary_50,
                shape: BoxShape.circle,
              ),
              child: Text(
                _initials(leadName),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: DesignTokens.color_primary_700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    leadName,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: DesignTokens.color_text_primary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      _typePill(type, urgent: urgent),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${task['dueAt'] ?? ''}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: DesignTokens.color_text_tertiary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: DesignTokens.color_text_tertiary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _taskList(
    String title,
    List<Map<String, dynamic>> tasks, {
    bool urgent = false,
  }) {
    return _panel(
      title: title,
      count: tasks.length,
      urgent: urgent,
      child: tasks.isEmpty
          ? _emptyLine('Nothing here.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _withDividers(
                tasks
                    .map((task) => _taskRow(task, urgent: urgent))
                    .toList(growable: false),
              ),
            ),
    );
  }

  Widget _visitRow(Map<String, dynamic> visit) {
    final lead = visit['lead'];
    final leadId = lead is Map<String, dynamic> ? lead['id'] : null;
    final leadName = lead is Map<String, dynamic>
        ? '${lead['name'] ?? ''}'
        : '';
    final scheduled = DateTime.tryParse('${visit['scheduledAt'] ?? ''}');
    final day = scheduled == null ? '--' : '${scheduled.day}';
    final month = scheduled == null
        ? ''
        : const [
            'JAN',
            'FEB',
            'MAR',
            'APR',
            'MAY',
            'JUN',
            'JUL',
            'AUG',
            'SEP',
            'OCT',
            'NOV',
            'DEC',
          ][scheduled.month - 1];
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: leadId is String ? () => context.push('/leads/$leadId') : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: DesignTokens.color_accent_50,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: DesignTokens.color_accent_100),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    day,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      height: 1.05,
                      color: DesignTokens.color_accent_700,
                    ),
                  ),
                  Text(
                    month,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: DesignTokens.color_accent_600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    leadName,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: DesignTokens.color_text_primary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${visit['location'] ?? ''} · ${visit['scheduledAt'] ?? ''}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: DesignTokens.color_text_tertiary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: DesignTokens.color_text_tertiary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _notificationRow(Map<String, dynamic> notification) {
    final id = '${notification['id'] ?? ''}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6),
            decoration: const BoxDecoration(
              color: DesignTokens.color_accent_400,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${notification['title'] ?? ''}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: DesignTokens.color_text_primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${notification['body'] ?? ''}',
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.45,
                    color: DesignTokens.color_text_secondary,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: id.isEmpty ? null : () => _markRead(id),
            child: const Text('Mark read'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        const Text(
          'DASHBOARD',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
            color: DesignTokens.color_primary_600,
          ),
        ),
        const SizedBox(height: 4),
        Text('Home', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(
          'Here is what needs your attention today.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        if (_error != null)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: DesignTokens.color_semantic_danger_bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: DesignTokens.color_semantic_danger_border,
              ),
            ),
            child: Text(
              _error!,
              style: const TextStyle(
                color: DesignTokens.color_semantic_danger_fg,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: _statCard(
                      icon: Icons.error_outline_rounded,
                      label: 'Overdue: ${_overdue.length}',
                      hint: 'Reach out to these first',
                      tint: DesignTokens.color_semantic_danger_bg,
                      ink: DesignTokens.color_semantic_danger_fg,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _statCard(
                      icon: Icons.schedule,
                      label: 'Today: ${_today.length}',
                      hint: 'Tasks planned for today',
                      tint: DesignTokens.color_accent_50,
                      ink: DesignTokens.color_accent_700,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _statCard(
                      icon: Icons.location_on_outlined,
                      label: 'Visits: ${_visits.length}',
                      hint: 'Site visits on the calendar',
                      tint: DesignTokens.color_primary_50,
                      ink: DesignTokens.color_primary_700,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _statCard(
                      icon: Icons.people_outline,
                      label: 'No next action: $_withoutNextAction',
                      hint: 'Give every lead a next step',
                      tint: DesignTokens.color_semantic_info_bg,
                      ink: DesignTokens.color_semantic_info_fg,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => context.push('/visits'),
              icon: const Icon(Icons.location_on_outlined, size: 18),
              label: const Text('Site visits'),
            ),
          ),
          _taskList('Overdue', _overdue, urgent: true),
          _taskList('Today', _today),
          _panel(
            title: 'Upcoming visits',
            count: _visits.length,
            child: _visits.isEmpty
                ? _emptyLine('No upcoming site visits.')
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _withDividers(
                      _visits.map(_visitRow).toList(growable: false),
                    ),
                  ),
          ),
          _panel(
            title: 'Notifications',
            count: _notifications.length,
            child: _notifications.isEmpty
                ? _emptyLine('No unread notifications.')
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _withDividers(
                      _notifications
                          .map(_notificationRow)
                          .toList(growable: false),
                    ),
                  ),
          ),
        ],
      ],
    );
  }
}
