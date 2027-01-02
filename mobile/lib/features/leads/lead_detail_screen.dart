import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/features/leads/lead_journey_panel.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class LeadDetailScreen extends ConsumerStatefulWidget {
  const LeadDetailScreen({super.key, required this.leadId});

  final String leadId;

  @override
  ConsumerState<LeadDetailScreen> createState() => _LeadDetailScreenState();
}

class _LeadDetailScreenState extends ConsumerState<LeadDetailScreen> {
  Map<String, dynamic>? _lead;
  List<Map<String, dynamic>> _activities = const [];
  Map<String, dynamic>? _journey;
  bool _loading = true;
  bool _logging = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final dio = ref.read(dioProvider);
      final leadResponse = await dio.get<Map<String, dynamic>>(
        '/leads/${widget.leadId}',
      );
      final activitiesResponse = await dio.get<Map<String, dynamic>>(
        '/leads/${widget.leadId}/activities',
      );
      final activityData = activitiesResponse.data ?? const <String, dynamic>{};
      final rawItems = activityData['items'];
      final items = rawItems is List
          ? rawItems.whereType<Map<String, dynamic>>().toList(growable: false)
          : const <Map<String, dynamic>>[];
      Map<String, dynamic>? journey;
      try {
        final journeyResponse = await dio.get<Map<String, dynamic>>(
          '/leads/${widget.leadId}/journey',
        );
        journey = journeyResponse.data;
      } catch (_) {
        // The journey is a presentation model; keep the lead usable if it fails.
        journey = null;
      }
      if (!mounted) return;
      setState(() {
        _lead = leadResponse.data ?? const <String, dynamic>{};
        _activities = items;
        _journey = journey;
        _loading = false;
        _error = null;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not load the lead.';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load the lead.';
        _loading = false;
      });
    }
  }

  Future<void> _edit() async {
    final changed = await context.push<bool>('/leads/${widget.leadId}/edit');
    if (changed == true) {
      await _load();
    }
  }

  Future<void> _promptContact(String channel) async {
    if (_lead?['doNotContact'] == true) return;
    final outcomeController = TextEditingController();
    final noteController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          channel == 'WHATSAPP' ? 'Log WhatsApp outcome' : 'Log call outcome',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: outcomeController,
              decoration: const InputDecoration(
                labelText: 'Outcome',
                hintText: 'Connected, No answer, Callback later',
              ),
            ),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(labelText: 'Note'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Log outcome'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      outcomeController.dispose();
      noteController.dispose();
      return;
    }
    final outcome = outcomeController.text.trim();
    final note = noteController.text.trim();
    outcomeController.dispose();
    noteController.dispose();
    if (outcome.isEmpty) {
      if (mounted) {
        setState(() => _error = 'Outcome is required to log a contact.');
      }
      return;
    }
    setState(() {
      _logging = true;
      _error = null;
    });
    try {
      await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/leads/${widget.leadId}/contacts',
            data: {
              'channel': channel,
              'outcome': outcome,
              if (note.isNotEmpty) 'note': note,
            },
          );
      await _load();
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not log the contact.';
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not log the contact.');
      }
    } finally {
      if (mounted) {
        setState(() => _logging = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lead')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final lead = _lead;
    if (lead == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lead')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            _error ?? 'Lead not found.',
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ),
      );
    }
    final stage = lead['stage'];
    final stageName = stage is Map<String, dynamic> ? stage['name'] : null;
    final assigned = lead['assignedUser'];
    final assignedName = assigned is Map<String, dynamic>
        ? assigned['name']
        : null;
    final doNotContact = lead['doNotContact'] == true;
    final phone = '${lead['phone'] ?? ''}';
    return Scaffold(
      appBar: AppBar(
        title: Text('${lead['name'] ?? 'Lead'}'),
        actions: [
          IconButton(
            tooltip: 'Edit lead',
            icon: const Icon(Icons.edit),
            onPressed: _edit,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${lead['leadNumber'] ?? ''} · ${stageName ?? ''}',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text('Phone: $phone'),
          if (lead['email'] != null) Text('Email: ${lead['email']}'),
          if (lead['location'] != null) Text('Location: ${lead['location']}'),
          Text('Priority: ${lead['priority'] ?? ''}'),
          Text('Assigned: ${assignedName ?? 'Unassigned'}'),
          if (lead['notes'] != null) ...[
            const SizedBox(height: 8),
            Text('Notes: ${lead['notes']}'),
          ],
          const SizedBox(height: 16),
          LeadJourneyPanel(journey: _journey),
          if (doNotContact)
            Text(
              'Do not contact. Call and message actions are disabled.',
              style: TextStyle(color: theme.colorScheme.error),
            )
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _logging ? null : () => _promptContact('CALL'),
                    icon: const Icon(Icons.call),
                    label: const Text('Call'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _logging
                        ? null
                        : () => _promptContact('WHATSAPP'),
                    icon: const Icon(Icons.chat),
                    label: const Text('WhatsApp'),
                  ),
                ),
              ],
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _error!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          const SizedBox(height: 16),
          Text('Timeline', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_activities.isEmpty)
            const Text('No activity yet.')
          else
            ..._activities.map(
              (activity) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${activity['summary'] ?? ''}'),
                subtitle: Text(
                  [
                    '${activity['type'] ?? ''}',
                    if (activity['occurredAt'] != null)
                      '${activity['occurredAt']}',
                  ].join(' · '),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
