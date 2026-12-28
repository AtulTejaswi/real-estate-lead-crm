import 'package:crm_mobile/app.dart';
import 'package:crm_mobile/features/auth/auth_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await restoreSession();
  runApp(const ProviderScope(child: CrmApp()));
}
