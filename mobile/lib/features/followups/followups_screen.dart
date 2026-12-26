import 'dart:math';

import 'package:crm_mobile/core/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const List<String> _taskTypes = [
  'CALL',
  'WHATSAPP',
  'MEETING',
  'SITE_VISIT',
  'EMAIL',
  'OTHER',
];

class FollowUpsScreen extends ConsumerStatefulWidget {
  const FollowUpsScreen({super.key});

  @override
  ConsumerState<FollowUpsScreen> createState() => _FollowUpsScreenState();
}

class _FollowUpsScreenState extends ConsumerState<FollowUpsScreen> {
  String _view = 'today';
  List<Map<String, dynamic>> _tasks = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;
  String? _notice;

  // Dialog controllers live as long as the screen. Disposing them right after showDialog()
  // returns can race the dialog's exit animation ("used after being disposed").
  final TextEditingController _outcomeController = TextEditingController();
  final TextEditingController _nextDueController = TextEditingController();
  final ValueNotifier<String> _nextType = ValueNotifier<String>('CALL');
  final TextEditingController _rescheduleDueController =
      TextEditingController();
  final TextEditingController _cancelReasonController = TextEditingController();
  final TextEditingController _newDueController = TextEditingController();
  final TextEditingController _newNotesController = TextEditingController();

  static String _defaultDue(int days) =>
      DateTime.now().add(Duration(days: days)).toUtc().toIso8601String();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _outcomeController.dispose();
    _nextDueController.dispose();
    _nextType.dispose();
    _rescheduleDueController.dispose();
    _cancelReasonController.dispose();
    _newDueController.dispose();
    _newNotesController.dispose();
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
          .get<Map<String, dynamic>>(
            '/follow-ups',
            queryParameters: {'view': _view, 'size': 50},
          );
      final data = response.data ?? const <String, dynamic>{};
      final rawItems = data['items'];
      final items = rawItems is List
          ? rawItems.whereType<Map<String, dynamic>>().toList(growable: false)
          : const <Map<String, dynamic>>[];
      if (!mounted) return;
      setState(() {
        _tasks = items;
        _loading = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not load follow-ups.';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load follow-ups.';
        _loading = false;
      });
    }
  }

  void _selectView(String view) {
    setState(() => _view = view);
    _load();
  }

  Future<void> _complete(Map<String, dynamic> task) async {
    _outcomeController.clear();
    _nextType.value = 'CALL';
    _nextDueController.text = _defaultDue(1);
    var scheduleNext = false;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Complete follow-up'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _outcomeController,
                  decoration: const InputDecoration(labelText: 'Outcome'),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: scheduleNext,
                  onChanged: (value) =>
                      setDialogState(() => scheduleNext = value ?? false),
                  title: const Text('Schedule the next follow-up'),
                ),
                if (scheduleNext) ...[
                  ValueListenableBuilder<String>(
                    valueListenable: _nextType,
                    builder: (context, value, _) =>
                        DropdownButtonFormField<String>(
                          initialValue: value,
                          decoration: const InputDecoration(
                            labelText: 'Next type',
                          ),
                          items: _taskTypes
                              .map(
                                (type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                ),
                              )
                              .toList(),
                          onChanged: (selected) {
                            if (selected != null) _nextType.value = selected;
                          },
                        ),
                  ),
                  TextField(
                    controller: _nextDueController,
                    decoration: const InputDecoration(
                      labelText: 'Next due (ISO time)',
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Complete'),
            ),
          ],
        ),
      ),
    );
    final outcome = _outcomeController.text.trim();
    final nextDue = _nextDueController.text.trim();
    final nextTypeValue = _nextType.value;
    if (confirmed != true) return;
    if (outcome.isEmpty) {
      setState(() => _error = 'Outcome is required to complete a follow-up.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      final response = await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/follow-ups/${task['id']}/complete',
            options: Options(headers: {'If-Match': '"${task['version']}"'}),
            data: {
              'outcome': outcome,
              if (scheduleNext)
                'scheduleNext': {'type': nextTypeValue, 'dueAt': nextDue},
            },
          );
      final data = response.data ?? const <String, dynamic>{};
      if (!mounted) return;
      setState(() {
        _notice = data['nextTask'] != null
            ? 'Completed. The next follow-up is scheduled.'
            : 'Completed. Schedule the next action for this lead.';
      });
      await _load();
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not complete the follow-up.';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reschedule(Map<String, dynamic> task) async {
    _rescheduleDueController.text = _defaultDue(1);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reschedule follow-up'),
        content: TextField(
          controller: _rescheduleDueController,
          decoration: const InputDecoration(labelText: 'New due (ISO time)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    final dueAt = _rescheduleDueController.text.trim();
    if (confirmed != true || dueAt.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/follow-ups/${task['id']}/reschedule',
            options: Options(headers: {'If-Match': '"${task['version']}"'}),
            data: {'dueAt': dueAt},
          );
      if (!mounted) return;
      setState(() => _notice = 'Follow-up rescheduled.');
      await _load();
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not reschedule the follow-up.';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel(Map<String, dynamic> task) async {
    _cancelReasonController.clear();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel follow-up'),
        content: TextField(
          controller: _cancelReasonController,
          decoration: const InputDecoration(labelText: 'Reason'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cancel task'),
          ),
        ],
      ),
    );
    final reason = _cancelReasonController.text.trim();
    if (confirmed != true) return;
    if (reason.isEmpty) {
      setState(() => _error = 'Reason is required to cancel a follow-up.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/follow-ups/${task['id']}/cancel',
            options: Options(headers: {'If-Match': '"${task['version']}"'}),
            data: {'reason': reason},
          );
      if (!mounted) return;
      setState(() => _notice = 'Follow-up cancelled.');
      await _load();
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not cancel the follow-up.';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _scheduleNew() async {
    final leadsResponse = await ref
        .read(dioProvider)
        .get<Map<String, dynamic>>('/leads', queryParameters: {'size': 100});
    final leadData = leadsResponse.data ?? const <String, dynamic>{};
    final rawLeads = leadData['items'];
    final leads = rawLeads is List
        ? rawLeads.whereType<Map<String, dynamic>>().toList(growable: false)
        : const <Map<String, dynamic>>[];
    if (!mounted) return;
    if (leads.isEmpty) {
      setState(() => _error = 'Add a lead first.');
      return;
    }
    var leadId = '${leads.first['id']}';
    var type = 'CALL';
    _newDueController.text = _defaultDue(1);
    _newNotesController.clear();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Schedule follow-up'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: leadId,
                  decoration: const InputDecoration(labelText: 'Lead'),
                  items: leads
                      .map(
                        (lead) => DropdownMenuItem(
                          value: '${lead['id']}',
                          child: Text(
                            '${lead['leadNumber'] ?? ''} ${lead['name'] ?? ''}',
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) leadId = value;
                  },
                ),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: _taskTypes
                      .map(
                        (item) =>
                            DropdownMenuItem(value: item, child: Text(item)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) type = value;
                  },
                ),
                TextField(
                  controller: _newDueController,
                  decoration: const InputDecoration(
                    labelText: 'Due (ISO time)',
                  ),
                ),
                TextField(
                  controller: _newNotesController,
                  decoration: const InputDecoration(labelText: 'Notes'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Schedule'),
            ),
          ],
        ),
      ),
    );
    final dueAt = _newDueController.text.trim();
    final notes = _newNotesController.text.trim();
    if (confirmed != true) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      final key =
          'mobile-${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 32)}';
      await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/follow-ups',
            options: Options(headers: {'Idempotency-Key': key}),
            data: {
              'leadId': leadId,
              'type': type,
              'dueAt': dueAt,
              if (notes.isNotEmpty) 'notes': notes,
            },
          );
      if (!mounted) return;
      setState(() => _notice = 'Follow-up scheduled.');
      await _load();
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not schedule the follow-up.';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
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
                child: Text('Follow-ups', style: theme.textTheme.headlineSmall),
              ),
              FilledButton.icon(
                onPressed: _busy ? null : _scheduleNew,
                icon: const Icon(Icons.add),
                label: const Text('Schedule'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              for (final entry in const [
                ('overdue', 'Overdue'),
                ('today', 'Today'),
                ('upcoming', 'Upcoming'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(entry.$2),
                    selected: _view == entry.$1,
                    onSelected: (_) => _selectView(entry.$1),
                  ),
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
        if (_notice != null)
          Padding(padding: const EdgeInsets.all(16), child: Text(_notice!)),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _tasks.isEmpty
              ? const Center(child: Text('No follow-ups in this view.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _tasks.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final task = _tasks[index];
                    final lead = task['lead'];
                    final leadName = lead is Map<String, dynamic>
                        ? '${lead['name'] ?? ''}'
                        : '';
                    final assignee = task['assignee'];
                    final assigneeName = assignee is Map<String, dynamic>
                        ? '${assignee['name'] ?? ''}'
                        : '';
                    final isOpen = task['status'] == 'OPEN';
                    final status = '${task['status'] ?? ''}';
                    final outcome = task['outcome'];
                    final subtitleParts = <String>[
                      '${task['type'] ?? ''}',
                      '${task['dueAt'] ?? ''}',
                      if (assigneeName.isNotEmpty) assigneeName,
                      status,
                      if (outcome != null) '$outcome',
                    ];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(leadName),
                      subtitle: Text(subtitleParts.join(' · ')),
                      onTap: lead is Map<String, dynamic>
                          ? () => context.push('/leads/${lead['id']}')
                          : null,
                      trailing: isOpen
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Complete',
                                  icon: const Icon(Icons.check_circle_outline),
                                  onPressed: _busy
                                      ? null
                                      : () => _complete(task),
                                ),
                                PopupMenuButton<String>(
                                  tooltip: 'More actions',
                                  onSelected: (value) {
                                    if (value == 'reschedule') {
                                      _reschedule(task);
                                    } else if (value == 'cancel') {
                                      _cancel(task);
                                    }
                                  },
                                  itemBuilder: (context) => const [
                                    PopupMenuItem(
                                      value: 'reschedule',
                                      child: Text('Reschedule'),
                                    ),
                                    PopupMenuItem(
                                      value: 'cancel',
                                      child: Text('Cancel'),
                                    ),
                                  ],
                                ),
                              ],
                            )
                          : null,
                    );
                  },
                ),
        ),
      ],
    );
  }
}
