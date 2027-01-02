import 'package:crm_mobile/features/auth/auth_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';

/// Local device unlock for the mobile app. This is not server-side MFA.
///
/// The app hides its content while it is in the app switcher. After the idle
/// threshold the user unlocks with the device biometrics or PIN, pattern or
/// password. When device authentication is unavailable or cancelled, the user
/// can always fall back to the normal password sign-in.
class DeviceUnlock extends StatefulWidget {
  const DeviceUnlock({
    super.key,
    required this.child,
    this.idleTimeout = const Duration(minutes: 5),
    this.authenticate,
  });

  final Widget child;
  final Duration idleTimeout;
  final Future<bool> Function()? authenticate;

  @override
  State<DeviceUnlock> createState() => _DeviceUnlockState();
}

class _DeviceUnlockState extends State<DeviceUnlock>
    with WidgetsBindingObserver {
  bool _locked = false;
  bool _hidden = false;
  DateTime? _backgroundedAt;
  bool _authenticating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _backgroundedAt ??= DateTime.now();
      if (sessionSignedIn.value && !_hidden) {
        setState(() => _hidden = true);
      }
    } else if (state == AppLifecycleState.resumed) {
      final since = _backgroundedAt;
      _backgroundedAt = null;
      if (_hidden) {
        final away = since == null
            ? Duration.zero
            : DateTime.now().difference(since);
        final shouldLock = sessionSignedIn.value && away >= widget.idleTimeout;
        setState(() {
          _hidden = false;
          if (shouldLock) _locked = true;
        });
        if (shouldLock) {
          _unlock();
        }
      }
    }
  }

  Future<bool> _deviceAuth() async {
    final custom = widget.authenticate;
    if (custom != null) return custom();
    try {
      final auth = LocalAuthentication();
      final supported = await auth.isDeviceSupported();
      if (!supported) return false;
      return await auth.authenticate(
        localizedReason: 'Unlock Real Estate CRM',
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false;
    }
  }

  Future<void> _unlock() async {
    if (_authenticating) return;
    setState(() => _authenticating = true);
    final ok = await _deviceAuth();
    if (!mounted) return;
    setState(() {
      _authenticating = false;
      if (ok) _locked = false;
    });
  }

  Future<void> _usePassword() async {
    await clearSession();
    if (!mounted) return;
    setState(() => _locked = false);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(offstage: _hidden || _locked, child: widget.child),
        if (_hidden && !_locked)
          const ColoredBox(
            color: Color(0xFF0E372D),
            child: Center(
              child: Text(
                'Real Estate CRM',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        if (_locked)
          Material(
            color: const Color(0xFFF5F2EC),
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lock_outline, size: 40),
                      const SizedBox(height: 16),
                      const Text(
                        'Unlock to continue',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Use your device PIN, pattern, password or biometrics.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      if (_authenticating)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: Text('Waiting for device unlock…'),
                        ),
                      FilledButton(
                        onPressed: _authenticating ? null : _unlock,
                        child: const Text('Unlock'),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _authenticating ? null : _usePassword,
                        child: const Text('Use password instead'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
