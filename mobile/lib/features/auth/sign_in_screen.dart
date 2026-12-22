import 'package:crm_mobile/core/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// Phase 1 shell: layout only. Sign-in, MFA and error states are built in Phase 2.
class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign in'),
        leading: BackButton(onPressed: () => context.go('/home')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(DesignTokens.spacing_4),
        children: [
          Text('Sign in', style: theme.textTheme.headlineSmall),
          const SizedBox(height: DesignTokens.spacing_4),
          const TextField(
            enabled: false,
            decoration: InputDecoration(labelText: 'Organisation'),
          ),
          const SizedBox(height: DesignTokens.spacing_3),
          const TextField(
            enabled: false,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(labelText: 'Email'),
          ),
          const SizedBox(height: DesignTokens.spacing_3),
          const TextField(
            enabled: false,
            obscureText: true,
            decoration: InputDecoration(labelText: 'Password'),
          ),
          const SizedBox(height: DesignTokens.spacing_4),
          const FilledButton(onPressed: null, child: Text('Sign in')),
          const SizedBox(height: DesignTokens.spacing_4),
          Container(
            padding: const EdgeInsets.all(DesignTokens.spacing_3),
            decoration: BoxDecoration(
              color: DesignTokens.color_semantic_info_bg,
              border: Border.all(
                color: DesignTokens.color_semantic_info_border,
              ),
              borderRadius: BorderRadius.circular(DesignTokens.radius_md),
            ),
            child: const Text(
              'Phase 1 shell only. Sign-in and MFA connect to the API in Phase 2.',
              style: TextStyle(
                fontSize: DesignTokens.type_sm_size,
                color: DesignTokens.color_semantic_info_fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
