import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/core/theme/brand_mark.dart';
import 'package:crm_mobile/core/theme/tokens.dart';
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
    if (defaultApiBaseUrl.isEmpty) {
      setState(
        () => _error =
            'This app build has no server address. Contact your administrator.',
      );
      return;
    }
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
      final refreshToken = data['refreshToken'];
      if (accessToken is String && accessToken.isNotEmpty) {
        await startSession(
          accessToken: accessToken,
          refreshToken: refreshToken is String ? refreshToken : null,
        );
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              decoration: const BoxDecoration(
                color: DesignTokens.color_primary_800,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      BrandMark(size: 32),
                      SizedBox(width: 10),
                      Text(
                        'Real Estate CRM',
                        style: TextStyle(
                          color: DesignTokens.color_text_inverse,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'BUILT FOR PROPERTY TEAMS',
                    style: TextStyle(
                      color: DesignTokens.color_accent_200,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Every enquiry,\nfollowed through.',
                    style: TextStyle(
                      color: DesignTokens.color_text_inverse,
                      fontSize: 30,
                      height: 1.12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'From the first call to the closed deal. Leads, follow-ups and site visits in one calm workspace.',
                    style: TextStyle(
                      color: DesignTokens.color_text_inverse.withValues(
                        alpha: 0.78,
                      ),
                      fontSize: 13.5,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -18),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                decoration: BoxDecoration(
                  color: DesignTokens.color_surface_card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: DesignTokens.color_surface_border),
                  boxShadow: [
                    BoxShadow(
                      color: DesignTokens.color_primary_900.withValues(
                        alpha: 0.08,
                      ),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'WELCOME BACK',
                      style: TextStyle(
                        color: DesignTokens.color_primary_600,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Sign in',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: DesignTokens.color_text_primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Enter your workspace details to open your desk.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: DesignTokens.color_text_secondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _organisationController,
                      decoration: const InputDecoration(
                        labelText: 'Organisation',
                        prefixIcon: Icon(Icons.apartment_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.mail_outline),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _passwordController,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                      obscureText: true,
                    ),
                    const SizedBox(height: 22),
                    _isLoading
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _login,
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('Sign in'),
                                  SizedBox(width: 6),
                                  Icon(Icons.arrow_forward, size: 18),
                                ],
                              ),
                            ),
                          ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Container(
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
                    ],
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => context.go('/forgot-password'),
                        child: const Text('Forgot password?'),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Divider(),
                    const SizedBox(height: 12),
                    const Text(
                      'New to your team? Ask your Admin to send an invitation to your work email. Access is limited to your role and organisation.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.55,
                        color: DesignTokens.color_text_tertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
