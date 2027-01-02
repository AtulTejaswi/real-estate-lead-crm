import 'dart:async';

import 'package:crm_mobile/core/router/app_router.dart';
import 'package:crm_mobile/core/security/device_unlock.dart';
import 'package:crm_mobile/core/theme/app_theme.dart';
import 'package:crm_mobile/features/auth/auth_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class CrmApp extends StatefulWidget {
  const CrmApp({super.key, this.router});

  final GoRouter? router;

  @override
  State<CrmApp> createState() => _CrmAppState();
}

class _CrmAppState extends State<CrmApp> with WidgetsBindingObserver {
  late final GoRouter _router = widget.router ?? createAppRouter();
  late final bool _ownsRouter = widget.router == null;
  DateTime? _backgroundedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _backgroundedAt ??= DateTime.now();
      return;
    }
    if (state == AppLifecycleState.resumed) {
      final backgroundedAt = _backgroundedAt;
      _backgroundedAt = null;
      if (sessionSignedIn.value &&
          shouldLockForInactivity(backgroundedAt, DateTime.now())) {
        // Sign out after a long time in the background. The router listens to
        // sessionSignedIn and opens the sign-in screen.
        unawaited(clearSession());
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_ownsRouter) {
      _router.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Real Estate CRM',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: _router,
      builder: (context, child) =>
          DeviceUnlock(child: child ?? const SizedBox.shrink()),
    );
  }
}
