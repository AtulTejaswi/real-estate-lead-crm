import 'dart:math';

import 'package:crm_mobile/core/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const List<String> _outcomes = [
  'COMPLETED',
  'NO_SHOW',
  'CANCELLED',
  'RESCHEDULED',
];

class VisitsScreen extends ConsumerStatefulWidget {
  const VisitsScreen({super.key});

  @override
  ConsumerState<VisitsScreen> createState() => _VisitsScreenState();
}

class _VisitsScreenState extends ConsumerState<VisitsScreen> {
  List<Map<String, dynamic>> _visits = const [];
  Map<String, dynamic>? _me;
  bool _loading = true;
  bool _busy = false;
  String? _error;
  String? _notice;

  // Dialog controllers live as long as the screen. Disposing them right after showDialog()
  // returns can race the dialog's exit animation ("used after being disposed").
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _feedbackController = TextEditingController();
  final TextEditingController _rescheduledController = TextEditingController();

  static String _defaultTime(int days) =>
      DateTime.now().add(Duration(days: days)).toUtc().toIso8601String();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _locationController.dispose();
    _timeController.dispose();
    _feedbackController.dispose();
    _rescheduledController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final dio = ref.read(dioProvider);
      final visitsResponse = await dio.get<Map<String, dynamic>>(
        '/site-visits',
        queryParameters: {'size': 50},
      );
      Map<String, dynamic>? me;
      try {
        final meResponse = await dio.get<Map<String, dynamic>>('/me');
        me = meResponse.data;
      } catch (_) {
        me = null;
      }
      final data = visitsResponse.data ?? const <String, dynamic>{};
      final rawItems = data['items'];
      final items = rawItems is List
          ? rawItems.whereType<Map<String, dynamic>>().toList(growable: false)
          : const <Map<String, dynamic>>[];
      if (!mounted) return;
      setState(() {
        _visits = items;
        _me = me;
        _loading = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not load site visits.';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load site visits.';
        _loading = false;
      });
    }
  }

  Future<void> _schedule() async {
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
    _locationController.clear();
    _timeController.text = _defaultTime(1);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Schedule site visit'),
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
                TextField(
                  controller: _timeController,
                  decoration: const InputDecoration(
                    labelText: 'Time (ISO date-time)',
                  ),
                ),
                TextField(
                  controller: _locationController,
                  decoration: const InputDecoration(labelText: 'Location'),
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
    final location = _locationController.text.trim();
    final scheduledAt = _timeController.text.trim();
    if (confirmed != true) return;
    final agentId = '${_me?['id'] ?? ''}';
    if (agentId.isEmpty) {
      setState(() => _error = 'Could not find the signed-in agent.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      final key =
          'visit-${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 32)}';
      await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/site-visits',
            options: Options(headers: {'Idempotency-Key': key}),
            data: {
              'leadId': leadId,
              'agentId': agentId,
              'scheduledAt': scheduledAt,
              'location': location,
            },
          );
      if (!mounted) return;
      setState(() => _notice = 'Site visit scheduled.');
      await _load();
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.code == 'AGENT_TIME_OVERLAP'
            ? '${problem.detail} Confirm the overlap to schedule anyway.'
            : (problem.detail.isNotEmpty
                  ? problem.detail
                  : 'Could not schedule the visit.');
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _recordOutcome(Map<String, dynamic> visit) async {
    var outcome = 'COMPLETED';
    _feedbackController.clear();
    _rescheduledController.text = _defaultTime(2);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Record visit outcome'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: outcome,
                  decoration: const InputDecoration(labelText: 'Outcome'),
                  items: _outcomes
                      .map(
                        (item) =>
                            DropdownMenuItem(value: item, child: Text(item)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => outcome = value);
                    }
                  },
                ),
                if (outcome == 'RESCHEDULED')
                  TextField(
                    controller: _rescheduledController,
                    decoration: const InputDecoration(
                      labelText: 'New time (ISO date-time)',
                    ),
                  ),
                TextField(
                  controller: _feedbackController,
                  decoration: const InputDecoration(labelText: 'Feedback'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Save outcome'),
            ),
          ],
        ),
      ),
    );
    final feedback = _feedbackController.text.trim();
    final rescheduledAt = _rescheduledController.text.trim();
    if (confirmed != true) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/site-visits/${visit['id']}/outcome',
            options: Options(headers: {'If-Match': '"${visit['version']}"'}),
            data: {
              'outcome': outcome,
              if (feedback.isNotEmpty) 'feedback': feedback,
              if (outcome == 'RESCHEDULED') 'rescheduledAt': rescheduledAt,
            },
          );
      if (!mounted) return;
      setState(() => _notice = 'Visit outcome recorded.');
      await _load();
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not record the outcome.';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Visits')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Site visits',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                FilledButton.icon(
                  onPressed: _busy ? null : _schedule,
                  icon: const Icon(Icons.add),
                  label: const Text('Schedule'),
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
                : _visits.isEmpty
                ? const Center(child: Text('No site visits yet.'))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _visits.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final visit = _visits[index];
                      final lead = visit['lead'];
                      final leadName = lead is Map<String, dynamic>
                          ? '${lead['name'] ?? ''}'
                          : '';
                      final status = '${visit['status'] ?? ''}';
                      final canRecord =
                          status == 'SCHEDULED' || status == 'RESCHEDULED';
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(leadName),
                        subtitle: Text(
                          [
                            '${visit['location'] ?? ''}',
                            '${visit['scheduledAt'] ?? ''}',
                            status,
                            if (visit['feedback'] != null)
                              '${visit['feedback']}',
                          ].join(' · '),
                        ),
                        trailing: canRecord
                            ? TextButton(
                                onPressed: _busy
                                    ? null
                                    : () => _recordOutcome(visit),
                                child: const Text('Outcome'),
                              )
                            : null,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
