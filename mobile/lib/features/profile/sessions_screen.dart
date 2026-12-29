import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/features/auth/auth_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SessionsScreen extends ConsumerStatefulWidget {
  const SessionsScreen({super.key});

  @override
  ConsumerState<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends ConsumerState<SessionsScreen> {
  List<Map<String, dynamic>> _sessions = [];
  bool _loading = true;
  bool _signingOutAll = false;
  String? _revokingId;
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
      final response =
          await ref.read(dioProvider).get<List<dynamic>>('/me/sessions');
      if (!mounted) return;
      setState(() {
        _sessions = (response.data ?? [])
            .whereType<Map<String, dynamic>>()
            .toList(growable: false);
        _loading = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _loading = false;
        _error = problem.status == 401
            ? 'Your session has expired. Sign in again.'
            : problem.detail.isNotEmpty
                ? problem.detail
                : 'Could not load your sessions.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load your sessions.';
      });
    }
  }

  Future<void> _revoke(String id) async {
    setState(() {
      _revokingId = id;
      _error = null;
    });
    try {
      await ref
          .read(dioProvider)
          .delete<dynamic>('/me/sessions/${Uri.encodeComponent(id)}');
      if (!mounted) return;
      setState(() {
        _sessions = _sessions
            .where((session) => session['id'] != id)
            .toList(growable: false);
        _revokingId = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _revokingId = null;
        _error = 'Could not sign out that session.';
      });
    }
  }

  Future<void> _signOutAll() async {
    setState(() {
      _signingOutAll = true;
      _error = null;
    });
    try {
      final refreshToken =
          currentRefreshToken ?? await readStoredToken(refreshTokenKey);
      await ref.read(dioProvider).post<dynamic>(
        '/auth/logout-all',
        data: {'refreshToken': refreshToken},
        options: Options(headers: {'X-Client-Type': 'mobile'}),
      );
      await clearSession();
      if (mounted) context.go('/sign-in');
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _signingOutAll = false;
        _error = 'Could not sign out all devices. Try again.';
      });
    }
  }

  String _deviceLabel(Map<String, dynamic> session) {
    final name = (session['deviceName'] as String?)?.trim();
    if (name != null && name.isNotEmpty) return name;
    final agent = (session['userAgent'] as String?)?.trim();
    if (agent != null && agent.isNotEmpty) return agent;
    return 'Unknown device';
  }

  String _formatTime(Object? raw) {
    if (raw is! String || raw.isEmpty) return 'Unknown';
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    final local = parsed.toLocal();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Devices and sessions'),
        leading: BackButton(onPressed: () => context.go('/profile')),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Sessions end after ${sessionIdleTimeout.inMinutes} minutes without activity.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            if (_error != null) ...[
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 16),
            ],
            if (_loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else ...[
              if (_sessions.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text('No active sessions.'),
                ),
              for (final session in _sessions) ...[
                _buildSessionTile(context, session),
                const Divider(),
              ],
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _signingOutAll ? null : _signOutAll,
                child: Text(
                  _signingOutAll
                      ? 'Signing out…'
                      : 'Sign out all devices',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'This also signs out this device.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSessionTile(BuildContext context, Map<String, dynamic> session) {
    final id = session['id'] as String? ?? '';
    final current = session['current'] == true;
    final label = _deviceLabel(session);
    final agent = (session['userAgent'] as String?)?.trim();
    final ip = (session['ip'] as String?)?.trim();
    final details = <String>[
      if (agent != null && agent.isNotEmpty) agent,
      if (ip != null && ip.isNotEmpty) 'IP: $ip',
      'Last used: ${_formatTime(session['lastUsedAt'])}',
      'Signed in: ${_formatTime(session['createdAt'])}',
      'Expires: ${_formatTime(session['expiresAt'])}',
    ];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(current ? Icons.smartphone : Icons.devices_outlined),
      title: Text(label),
      subtitle: Text(
        [
          if (current) 'This device',
          ...details,
        ].join('\n'),
      ),
      isThreeLine: true,
      trailing: current
          ? null
          : TextButton(
              onPressed: _revokingId == id || id.isEmpty
                  ? null
                  : () => _revoke(id),
              child: Text(_revokingId == id ? 'Signing out…' : 'Sign out'),
            ),
    );
  }
}
