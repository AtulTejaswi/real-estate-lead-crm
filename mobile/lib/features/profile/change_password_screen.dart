import 'package:crm_api/crm_api.dart';
import 'package:crm_mobile/core/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const String _tokenKey = 'access_token';
const int _minPasswordLength = 12;
const int _maxPasswordLength = 128;

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _submitting = false;
  String? _message;
  String? _error;

  Future<void> _submit() async {
    final newPassword = _newController.text;
    final length = newPassword.runes.length;
    if (length < _minPasswordLength || length > _maxPasswordLength) {
      setState(
        () => _error =
            'Password must be between $_minPasswordLength and $_maxPasswordLength characters.',
      );
      return;
    }
    if (newPassword != _confirmController.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }

    setState(() {
      _submitting = true;
      _message = null;
      _error = null;
    });
    try {
      const storage = FlutterSecureStorage();
      final token = await storage.read(key: _tokenKey);
      final api = SessionApi(ref.read(dioProvider), standardSerializers);
      await api.changePassword(
        changePasswordRequest: ChangePasswordRequest(
          (b) => b
            ..currentPassword = _currentController.text
            ..newPassword = newPassword,
        ),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (!mounted) return;
      setState(
        () => _message = 'Password updated. Other devices were signed out.',
      );
      _currentController.clear();
      _newController.clear();
      _confirmController.clear();
    } on DioException catch (e) {
      if (!mounted) return;
      final problem = ApiProblem.fromDioException(e);
      setState(() {
        _error = switch (problem.status) {
          400 => 'Current password is incorrect.',
          422 => 'Password does not meet the password policy.',
          401 => 'Your session has expired. Sign in again.',
          _ =>
            problem.detail.isNotEmpty
                ? problem.detail
                : 'Could not change the password.',
        };
      });
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error = 'Could not change the password. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Change password'),
        leading: BackButton(onPressed: () => context.go('/profile')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _currentController,
            decoration: const InputDecoration(labelText: 'Current password'),
            obscureText: true,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _newController,
            decoration: const InputDecoration(
              labelText: 'New password',
              helperText: '12 to 128 characters',
            ),
            obscureText: true,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _confirmController,
            decoration: const InputDecoration(
              labelText: 'Confirm new password',
            ),
            obscureText: true,
          ),
          const SizedBox(height: 24),
          _submitting
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Change password'),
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
        ],
      ),
    );
  }
}
