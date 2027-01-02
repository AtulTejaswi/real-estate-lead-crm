import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/core/theme/tokens.dart';
import 'package:crm_mobile/features/auth/auth_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const int _minPasswordLength = 12;

/// Opens from an invitation link (`/accept-invitation?token=...`). The workspace
/// is resolved from the token, so the invited agent never types an org slug.
/// Setting the password starts the session and lands on Home.
class AcceptInvitationScreen extends ConsumerStatefulWidget {
  const AcceptInvitationScreen({super.key, this.token = ''});

  final String token;

  @override
  ConsumerState<AcceptInvitationScreen> createState() =>
      _AcceptInvitationScreenState();
}

class _AcceptInvitationScreenState
    extends ConsumerState<AcceptInvitationScreen> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final password = _passwordController.text;
    if (password.length < _minPasswordLength) {
      setState(
        () => _error =
            'Use at least $_minPasswordLength characters for your password.',
      );
      return;
    }
    if (password != _confirmController.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final response = await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/auth/invitations/accept',
            data: {'token': widget.token, 'newPassword': password},
            options: Options(headers: {'X-Client-Type': 'mobile'}),
          );
      final data = response.data ?? const <String, dynamic>{};
      if (data['mfaRequired'] == true) {
        if (!mounted) return;
        context.go('/mfa', extra: '${data['mfaToken'] ?? ''}');
        return;
      }
      final accessToken = data['accessToken'];
      if (accessToken is String && accessToken.isNotEmpty) {
        await startSession(
          accessToken: accessToken,
          refreshToken: data['refreshToken'] is String
              ? data['refreshToken'] as String
              : null,
        );
        if (!mounted) return;
        context.go('/home');
      } else {
        setState(() => _error = 'Could not activate the account. Try again.');
      }
    } on DioException catch (e) {
      if (!mounted) return;
      final status = e.response?.statusCode;
      setState(() {
        if (status == 422) {
          _error = 'This password is too weak or too common. Choose another.';
        } else if (status == 400) {
          _error = 'This link is no longer valid. Ask your Admin for a new invitation.';
        } else if (e.response == null) {
          _error = 'No network connection. Check your internet and try again.';
        } else {
          _error = 'Could not activate the account. Try again.';
        }
      });
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Activate account')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Activate account',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'Set a password to open your workspace. You will sign in straight away.',
          ),
          const SizedBox(height: 16),
          if (widget.token.isEmpty)
            const Text(
              'This link is no longer valid. Ask your Admin for a new invitation.',
              style: TextStyle(color: DesignTokens.color_semantic_danger_fg),
            )
          else ...[
            TextField(
              controller: _passwordController,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'New password'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirmController,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(labelText: 'Confirm password'),
            ),
            const SizedBox(height: 16),
            if (_error != null) ...[
              Text(
                _error!,
                style: const TextStyle(
                  color: DesignTokens.color_semantic_danger_fg,
                ),
              ),
              const SizedBox(height: 12),
            ],
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _submitting ? null : _submit,
                child: Text(_submitting ? 'Activating…' : 'Activate account'),
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => context.go('/sign-in'),
            child: const Text('Go to sign in'),
          ),
        ],
      ),
    );
  }
}
