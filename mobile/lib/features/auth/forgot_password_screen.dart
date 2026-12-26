import 'package:crm_api/crm_api.dart';
import 'package:crm_mobile/core/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _organisationController = TextEditingController();
  final _emailController = TextEditingController();
  bool _submitting = false;
  String? _message;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _message = null;
      _error = null;
    });
    try {
      final api = AuthApi(ref.read(dioProvider), standardSerializers);
      await api.forgotPassword(
        forgotPasswordRequest: ForgotPasswordRequest(
          (b) => b
            ..organizationSlug = _organisationController.text.trim()
            ..email = _emailController.text.trim(),
        ),
      );
      if (!mounted) return;
      setState(() => _message = 'If an account exists, we sent instructions.');
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(
        () => _error = problem.detail.isNotEmpty
            ? problem.detail
            : 'Could not send the request.',
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not send the request. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  void dispose() {
    _organisationController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Forgot password'),
        leading: BackButton(onPressed: () => context.go('/sign-in')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _organisationController,
            decoration: const InputDecoration(labelText: 'Organisation'),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emailController,
            decoration: const InputDecoration(labelText: 'Email'),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 24),
          _submitting
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Send reset link'),
                ),
          if (_message != null) ...[
            const SizedBox(height: 16),
            Text(_message!),
          ],
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => context.go('/sign-in'),
            child: const Text('Back to sign in'),
          ),
        ],
      ),
    );
  }
}
