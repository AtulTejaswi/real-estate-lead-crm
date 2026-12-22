import 'package:crm_mobile/core/router/app_router.dart';
import 'package:crm_mobile/core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class CrmApp extends StatefulWidget {
  const CrmApp({super.key, this.router});

  final GoRouter? router;

  @override
  State<CrmApp> createState() => _CrmAppState();
}

class _CrmAppState extends State<CrmApp> {
  late final GoRouter _router = widget.router ?? createAppRouter();
  late final bool _ownsRouter = widget.router == null;

  @override
  void dispose() {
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
    );
  }
}
