import 'package:crm_mobile/app.dart';
import 'package:crm_mobile/core/router/app_router.dart';
import 'package:crm_mobile/core/theme/tokens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the Home shell with the DEV badge and five destinations', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: CrmApp()));
    await tester.pumpAndSettle();

    expect(find.text('Real Estate CRM'), findsOneWidget);
    expect(find.text('DEV'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Home'), findsNWidgets(2));
    expect(find.text('Leads'), findsOneWidget);
    expect(find.text('Follow-ups'), findsOneWidget);
    expect(find.text('Properties'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.textContaining('Phase 1 shell only'), findsOneWidget);
  });

  testWidgets('uses design token colours in the theme', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CrmApp()));
    await tester.pumpAndSettle();

    final BuildContext context = tester.element(find.byType(Scaffold).first);
    final ThemeData theme = Theme.of(context);

    expect(theme.colorScheme.primary, DesignTokens.color_primary_500);
    expect(theme.scaffoldBackgroundColor, DesignTokens.color_surface_page);
    expect(theme.appBarTheme.backgroundColor, DesignTokens.color_surface_card);
    expect(
      theme.textTheme.headlineSmall?.fontWeight,
      DesignTokens.type_xl_weight,
    );
    expect(
      theme.textTheme.titleMedium?.fontWeight,
      DesignTokens.typography_weights_semibold,
    );
  });

  testWidgets('navigates to Leads, Follow-ups, Properties and Profile', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: CrmApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Leads'));
    await tester.pumpAndSettle();
    expect(find.text('Add lead'), findsOneWidget);

    for (final label in ['Follow-ups', 'Properties']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.textContaining('Phase 1 shell only'), findsOneWidget);
    }

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Change password'), findsOneWidget);
    expect(find.text('Forgot password'), findsOneWidget);
  });

  testWidgets('sign-in form has enabled fields and a forgot-password link', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: CrmApp(router: createAppRouter(initialLocation: '/sign-in')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Organisation'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);

    final fields = tester
        .widgetList<TextField>(find.byType(TextField))
        .toList();
    expect(fields, hasLength(3));
    expect(fields.where((field) => field.enabled == false), isEmpty);

    final button = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Sign in'),
    );
    expect(button.onPressed, isNotNull);
    expect(find.text('Forgot password?'), findsOneWidget);
  });
}
