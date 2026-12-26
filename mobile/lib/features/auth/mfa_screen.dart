import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/features/auth/auth_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class MfaScreen extends ConsumerStatefulWidget {
  const MfaScreen({super.key, required this.mfaToken});

  final String mfaToken;

  @override
  ConsumerState<MfaScreen> createState() => _MfaScreenState();
}

class _MfaScreenState extends ConsumerState<MfaScreen> {
  final _codeController = TextEditingController();
  final _recoveryController = TextEditingController();
  bool _useRecovery = false;
  bool _submitting = false;
  String? _error;

  Future<void> _verify() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final payload = <String, dynamic>{'mfaToken': widget.mfaToken};
      if (_useRecovery) {
        payload['recoveryCode'] = _recoveryController.text.trim();
      } else {
        payload['code'] = _codeController.text.trim();
      }
      final response = await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/auth/mfa/verify',
            data: payload,
            options: Options(headers: {'X-Client-Type': 'mobile'}),
          );
      final accessToken = response.data?['accessToken'];
      if (accessToken is String && accessToken.isNotEmpty) {
        await writeStoredToken(accessTokenKey, accessToken);
        final refreshToken = response.data?['refreshToken'];
        if (refreshToken is String && refreshToken.isNotEmpty) {
          await writeStoredToken(refreshTokenKey, refreshToken);
        }
      }
      if (!mounted) return;
      GoRouter.maybeOf(context)?.go('/home');
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.code == 'INVALID_MFA_TOKEN'
            ? 'Your sign-in expired. Sign in again.'
            : 'That code is not valid. Try again.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not verify the code. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _recoveryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Two-factor verification'),
        leading: BackButton(onPressed: () => context.go('/sign-in')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Enter the 6-digit code from your authenticator app, or use a recovery code.',
          ),
          const SizedBox(height: 16),
          if (_useRecovery)
            TextField(
              controller: _recoveryController,
              decoration: const InputDecoration(labelText: 'Recovery code'),
            )
          else
            TextField(
              controller: _codeController,
              decoration: const InputDecoration(
                labelText: 'Authentication code',
              ),
              keyboardType: TextInputType.number,
              maxLength: 6,
            ),
          const SizedBox(height: 16),
          _submitting
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(onPressed: _verify, child: const Text('Verify')),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => setState(() {
              _useRecovery = !_useRecovery;
              _error = null;
            }),
            child: Text(
              _useRecovery
                  ? 'Use an authenticator code'
                  : 'Use a recovery code',
            ),
          ),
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
