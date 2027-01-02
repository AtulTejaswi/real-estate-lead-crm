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

class _WorkspaceChoice {
  const _WorkspaceChoice(this.token, this.workspaces);
  final String token;
  final List<Map<String, dynamic>> workspaces;
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _isLoading = false;
  bool _showPassword = false;
  String _rememberedSlug = '';
  String? _error;
  _WorkspaceChoice? _choice;

  @override
  void initState() {
    super.initState();
    _loadRemembered();
  }

  Future<void> _loadRemembered() async {
    final email = await readLastEmail();
    final slug = await readLastWorkspace();
    if (!mounted) return;
    setState(() {
      if (_emailController.text.isEmpty) _emailController.text = email;
      _rememberedSlug = slug;
    });
  }

  String _messageFor(DioException e) {
    if (e.response == null ||
        e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return 'No network connection. Check your internet and try again.';
    }
    final status = e.response?.statusCode;
    final problem = ApiProblem.fromDioException(e);
    if (status == 401) {
      return 'Email or password is not correct. Check both and try again.';
    }
    if (status == 429) {
      return 'Too many sign-in attempts. Wait a few minutes and try again.';
    }
    if (status == 400) {
      return 'Enter your email and password.';
    }
    if (problem.detail.isNotEmpty) {
      return problem.detail;
    }
    return 'Sign in could not be completed. Try again.';
  }

  Future<void> _login() async {
    if (defaultApiBaseUrl.isEmpty) {
      setState(
        () => _error =
            'This app build has no server address. Contact your administrator.',
      );
      return;
    }
    if (_isLoading) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final dio = ref.read(dioProvider);
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    try {
      Map<String, dynamic> data;
      try {
        data = await _postLogin(dio, email, password, _rememberedSlug);
      } on DioException catch (e) {
        // A remembered workspace may be stale. Try again without it so the
        // server can resolve the workspace from email and password.
        if (e.response?.statusCode == 401 && _rememberedSlug.isNotEmpty) {
          await forgetLastWorkspace();
          if (mounted) setState(() => _rememberedSlug = '');
          data = await _postLogin(dio, email, password, '');
        } else {
          rethrow;
        }
      }
      await _handleResult(data, email);
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _error = _messageFor(e));
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Sign in could not be completed. Try again.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<Map<String, dynamic>> _postLogin(
    Dio dio,
    String email,
    String password,
    String slug,
  ) async {
    final response = await dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {
        if (slug.isNotEmpty) 'organizationSlug': slug,
        'email': email,
        'password': password,
      },
      options: Options(headers: {'X-Client-Type': 'mobile'}),
    );
    return response.data ?? const <String, dynamic>{};
  }

  Future<void> _handleResult(Map<String, dynamic> data, String email) async {
    if (data['workspaceSelectionRequired'] == true) {
      final raw = data['workspaces'];
      final workspaces = raw is List
          ? raw.whereType<Map<String, dynamic>>().toList(growable: false)
          : const <Map<String, dynamic>>[];
      if (mounted) {
        setState(() {
          _choice = _WorkspaceChoice(
            '${data['workspaceToken'] ?? ''}',
            workspaces,
          );
          _passwordController.clear();
        });
      }
      return;
    }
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
    } else {
      if (mounted) {
        setState(() => _error = 'Sign in could not be completed. Try again.');
      }
      return;
    }
    final user = data['user'];
    final org = user is Map<String, dynamic> ? user['organization'] : null;
    final slug = org is Map<String, dynamic> ? '${org['slug'] ?? ''}' : '';
    await rememberSignIn(email, workspaceSlug: slug);
    if (!mounted) return;
    // MFA is optional. It is never forced after sign-in.
    context.go('/home');
  }

  Future<void> _chooseWorkspace(String slug) async {
    final choice = _choice;
    if (choice == null || _isLoading) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(
            '/auth/workspace',
            data: {'workspaceToken': choice.token, 'organizationSlug': slug},
            options: Options(headers: {'X-Client-Type': 'mobile'}),
          );
      await _handleResult(
        response.data ?? const <String, dynamic>{},
        _emailController.text.trim(),
      );
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _choice = null;
        _error = e.response?.statusCode == 401
            ? 'This workspace choice expired. Sign in again.'
            : _messageFor(e);
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signInToAnotherWorkspace() async {
    await forgetLastWorkspace();
    if (!mounted) return;
    setState(() {
      _rememberedSlug = '';
      _choice = null;
      _error = null;
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final choice = _choice;
    if (choice != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Choose a workspace')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Which workspace?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              'Your email and password match more than one workspace. Choose the one to open.',
            ),
            const SizedBox(height: 16),
            ...choice.workspaces.map(
              (workspace) => Card(
                child: ListTile(
                  minTileHeight: 56,
                  title: Text('${workspace['name'] ?? workspace['slug']}'),
                  subtitle: Text('${workspace['slug'] ?? ''}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _isLoading
                      ? null
                      : () => _chooseWorkspace('${workspace['slug'] ?? ''}'),
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(
                  color: DesignTokens.color_semantic_danger_fg,
                ),
              ),
            ],
            const SizedBox(height: 8),
            TextButton(
              onPressed: _isLoading ? null : _signInToAnotherWorkspace,
              child: const Text('Sign in to another workspace'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                decoration: const BoxDecoration(
                  color: DesignTokens.color_primary_800,
                ),
                child: const Row(
                  children: [
                    BrandMark(size: 28),
                    SizedBox(width: 10),
                    Text(
                      'Real Estate CRM',
                      style: TextStyle(
                        color: DesignTokens.color_text_inverse,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Sign in',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: DesignTokens.color_text_primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Use your work email and password.',
                      style: TextStyle(
                        fontSize: 14,
                        color: DesignTokens.color_text_secondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _emailController,
                      autofillHints: const [AutofillHints.username],
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      enableSuggestions: false,
                      autofocus: true,
                      onSubmitted: (_) => _passwordFocus.requestFocus(),
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.mail_outline),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      autofillHints: const [AutofillHints.password],
                      obscureText: !_showPassword,
                      textInputAction: TextInputAction.done,
                      autocorrect: false,
                      enableSuggestions: false,
                      onSubmitted: (_) => _login(),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: _showPassword
                              ? 'Hide password'
                              : 'Show password',
                          onPressed: () =>
                              setState(() => _showPassword = !_showPassword),
                          icon: Icon(
                            _showPassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Semantics(
                        liveRegion: true,
                        child: Container(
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
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _login,
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Sign in'),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () => context.go('/forgot-password'),
                          child: const Text('Forgot password?'),
                        ),
                        if (_rememberedSlug.isNotEmpty)
                          TextButton(
                            onPressed: _isLoading
                                ? null
                                : _signInToAnotherWorkspace,
                            child: const Text('Another workspace'),
                          ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 8),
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
            ],
          ),
        ),
      ),
    );
  }
}
