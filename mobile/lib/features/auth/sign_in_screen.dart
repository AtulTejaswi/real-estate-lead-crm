import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/features/auth/auth_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const String storageKey = accessTokenKey;

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _organisationController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  Future<void> _login() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/auth/login',
            data: {
              'organizationSlug': _organisationController.text.trim(),
              'email': _emailController.text.trim(),
              'password': _passwordController.text,
            },
            options: Options(headers: {'X-Client-Type': 'mobile'}),
          );
      final data = response.data ?? const <String, dynamic>{};
      if (data['mfaRequired'] == true) {
        if (!mounted) return;
        final mfaToken = (data['mfaToken'] as String?) ?? '';
        context.go('/mfa', extra: mfaToken);
        return;
      }
      final accessToken = data['accessToken'];
      if (accessToken is String && accessToken.isNotEmpty) {
        await writeStoredToken(accessTokenKey, accessToken);
      }
      final refreshToken = data['refreshToken'];
      if (refreshToken is String && refreshToken.isNotEmpty) {
        await writeStoredToken(refreshTokenKey, refreshToken);
      }
      if (!mounted) return;
      final user = data['user'];
      final mfaRequired =
          user is Map<String, dynamic> && user['mfaRequired'] == true;
      final mfaEnabled =
          user is Map<String, dynamic> && user['mfaEnabled'] == true;
      if (mfaRequired && !mfaEnabled) {
        context.go('/mfa-enrol');
      } else {
        context.go('/home');
      }
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = problem.status == 401
            ? 'Email, password or organisation is not correct.'
            : (problem.detail.isNotEmpty
                  ? problem.detail
                  : 'Login failed. Please try again.');
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Login failed. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _organisationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign in'),
        leading: BackButton(onPressed: () => context.go('/home')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Sign in',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _organisationController,
              decoration: const InputDecoration(labelText: 'Organisation'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            const SizedBox(height: 24),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _login,
                    child: const Text('Sign in'),
                  ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => context.go('/forgot-password'),
              child: const Text('Forgot password?'),
            ),
          ],
        ),
      ),
    );
  }
}
