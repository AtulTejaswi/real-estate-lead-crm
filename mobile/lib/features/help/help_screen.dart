import 'package:crm_mobile/core/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Keep in sync with pubspec version and the web app version.
const String appVersion = '0.1.0';

const List<String> onboardingSteps = [
  'Open Home to see overdue items, tasks due today and upcoming visits.',
  'Add a lead by hand on Leads, or import a CSV.',
  'Move each lead through the stages so no enquiry is left without a next step.',
  'Schedule a follow-up or a site visit from the lead so it stays active.',
];

String _platformName() {
  if (kIsWeb) return 'WEB';
  return defaultTargetPlatform == TargetPlatform.iOS ? 'IOS' : 'ANDROID';
}

class HelpScreen extends ConsumerStatefulWidget {
  const HelpScreen({super.key});

  @override
  ConsumerState<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends ConsumerState<HelpScreen> {
  final TextEditingController _reason = TextEditingController();
  bool _loading = true;
  bool _submitting = false;
  bool _updateRequired = false;
  String? _updateMessage;
  String? _supportContact;
  String? _helpUrl;
  String? _error;
  String? _deletionMessage;
  String? _deletionError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final response = await ref
          .read(dioProvider)
          .get<Map<String, dynamic>>(
            '/app-config',
            queryParameters: {
              'platform': _platformName(),
              'version': appVersion,
            },
          );
      final data = response.data ?? const <String, dynamic>{};
      final updateMessage = data['updateMessage'];
      final supportContact = data['supportContact'];
      final helpUrl = data['helpUrl'];
      if (!mounted) return;
      setState(() {
        _updateRequired = data['updateRequired'] == true;
        _updateMessage = updateMessage is String && updateMessage.isNotEmpty
            ? updateMessage
            : null;
        _supportContact = supportContact is String && supportContact.isNotEmpty
            ? supportContact
            : null;
        _helpUrl = helpUrl is String && helpUrl.isNotEmpty ? helpUrl : null;
        _loading = false;
        _error = null;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not load help details.';
        _loading = false;
      });
    }
  }

  Future<void> _submitDeletion() async {
    setState(() {
      _submitting = true;
      _deletionMessage = null;
      _deletionError = null;
    });
    try {
      final reason = _reason.text.trim();
      await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/me/deletion-request',
            data: {if (reason.isNotEmpty) 'reason': reason},
          );
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _deletionMessage = 'Your deletion request was sent to an Admin.';
        _reason.clear();
      });
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _submitting = false;
        _deletionError = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not send the deletion request.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Help')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          if (_updateRequired)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  _updateMessage ?? 'Please update the app.',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            ),
          Text('Getting started', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final step in onboardingSteps)
            ListTile(
              leading: const Icon(Icons.check_circle_outline),
              title: Text(step),
              dense: true,
            ),
          const SizedBox(height: 16),
          Text('Support', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_supportContact != null)
            SelectableText('Support contact: $_supportContact'),
          if (_helpUrl != null) ...[
            const SizedBox(height: 4),
            SelectableText(_helpUrl!),
          ],
          const SizedBox(height: 16),
          Text('Your data', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          const Text(
            'Ask an Admin to delete your account and personal data. '
            'When the request is completed, matching leads, files and history are erased.',
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _reason,
            decoration: const InputDecoration(labelText: 'Reason (optional)'),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _submitting ? null : _submitDeletion,
            child: Text(_submitting ? 'Sending…' : 'Request account deletion'),
          ),
          if (_deletionMessage != null) ...[
            const SizedBox(height: 8),
            Text(_deletionMessage!),
          ],
          if (_deletionError != null) ...[
            const SizedBox(height: 8),
            Text(
              _deletionError!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ],
          const SizedBox(height: 8),
          Text('App version $appVersion', style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
