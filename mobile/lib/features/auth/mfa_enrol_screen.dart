import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/features/auth/auth_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class MfaEnrolScreen extends ConsumerStatefulWidget {
  const MfaEnrolScreen({super.key});

  @override
  ConsumerState<MfaEnrolScreen> createState() => _MfaEnrolScreenState();
}

class _MfaEnrolScreenState extends ConsumerState<MfaEnrolScreen> {
  final _passwordController = TextEditingController();
  final _codeController = TextEditingController();
  String _step = 'password';
  String _secret = '';
  String _otpAuthUri = '';
  List<String> _recoveryCodes = [];
  bool _submitting = false;
  String? _error;

  String _errorMessage(ApiProblem problem) {
    return switch (problem.code) {
      'INVALID_CURRENT_PASSWORD' => 'Current password is incorrect.',
      'MFA_ALREADY_ENABLED' => 'MFA is already enabled.',
      'INVALID_CODE' => 'That code is not valid. Try again.',
      _ =>
        problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not complete MFA setup.',
    };
  }

  Future<void> _begin() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final token = await readStoredToken(accessTokenKey);
      final response = await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/me/mfa',
            data: {
              'action': 'begin',
              'currentPassword': _passwordController.text,
            },
            options: Options(headers: {'Authorization': 'Bearer $token'}),
          );
      if (!mounted) return;
      setState(() {
        _secret = (response.data?['secret'] as String?) ?? '';
        _otpAuthUri = (response.data?['otpAuthUri'] as String?) ?? '';
        _step = 'confirm';
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _error = _errorMessage(ApiProblem.fromDioException(e)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not start MFA setup. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _confirm() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final token = await readStoredToken(accessTokenKey);
      final response = await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/me/mfa',
            data: {
              'action': 'confirm',
              'currentPassword': _passwordController.text,
              'code': _codeController.text.trim(),
            },
            options: Options(headers: {'Authorization': 'Bearer $token'}),
          );
      if (!mounted) return;
      final codes = response.data?['recoveryCodes'];
      setState(() {
        _recoveryCodes = codes is List
            ? codes.whereType<String>().toList()
            : [];
        _step = 'done';
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _error = _errorMessage(ApiProblem.fromDioException(e)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not confirm MFA setup. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _continue() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final refreshToken = await readStoredToken(refreshTokenKey);
      if (refreshToken != null && refreshToken.isNotEmpty) {
        final response = await ref
            .read(dioProvider)
            .post<Map<String, dynamic>>(
              '/auth/refresh',
              data: {'refreshToken': refreshToken},
              options: Options(headers: {'X-Client-Type': 'mobile'}),
            );
        final accessToken = response.data?['accessToken'];
        final newRefresh = response.data?['refreshToken'];
        if (accessToken is String && accessToken.isNotEmpty) {
          await startSession(
            accessToken: accessToken,
            refreshToken: newRefresh is String && newRefresh.isNotEmpty
                ? newRefresh
                : refreshToken,
          );
        }
      }
      if (!mounted) return;
      GoRouter.maybeOf(context)?.go('/home');
    } catch (_) {
      if (!mounted) return;
      GoRouter.maybeOf(context)?.go('/sign-in');
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Set up two-factor authentication'),
        leading: BackButton(onPressed: () => context.go('/profile')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Admin accounts must use an authenticator app before they can open other pages.',
          ),
          const SizedBox(height: 16),
          if (_step == 'password') ...[
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: 'Current password'),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            _submitting
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _begin,
                    child: const Text('Start setup'),
                  ),
          ],
          if (_step == 'confirm') ...[
            const Text('Add this secret to your authenticator app.'),
            const SizedBox(height: 8),
            SelectableText(_secret),
            if (_otpAuthUri.isNotEmpty) ...[
              const SizedBox(height: 8),
              SelectableText(_otpAuthUri),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _codeController,
              decoration: const InputDecoration(labelText: 'Verification code'),
              keyboardType: TextInputType.number,
              maxLength: 6,
            ),
            const SizedBox(height: 16),
            _submitting
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _confirm,
                    child: const Text('Confirm'),
                  ),
          ],
          if (_step == 'done') ...[
            const Text(
              'Save these recovery codes now. They are shown only once.',
            ),
            const SizedBox(height: 8),
            for (final code in _recoveryCodes) Text(code),
            const SizedBox(height: 16),
            _submitting
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _continue,
                    child: const Text('Continue to CRM'),
                  ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}
