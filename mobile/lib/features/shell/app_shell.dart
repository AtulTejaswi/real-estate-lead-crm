import 'package:crm_mobile/core/theme/brand_mark.dart';
import 'package:crm_mobile/core/theme/tokens.dart';
import 'package:crm_mobile/features/auth/sign_out.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 54,
        leading: const Padding(
          padding: EdgeInsets.only(left: 14, top: 15, bottom: 15),
          child: BrandMark(size: 30),
        ),
        title: const Text('Real Estate CRM'),
        titleSpacing: 6,
        actions: [
          if (kDebugMode)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Center(child: _DevBadge()),
            ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await signOut(ref);
              if (context.mounted) context.go('/sign-in');
            },
          ),
        ],
      ),
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: DesignTokens.color_surface_card,
          border: Border(
            top: BorderSide(color: DesignTokens.color_surface_border),
          ),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people),
              label: 'Leads',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_note_outlined),
              selectedIcon: Icon(Icons.event_note),
              label: 'Follow-ups',
            ),
            NavigationDestination(
              icon: Icon(Icons.apartment_outlined),
              selectedIcon: Icon(Icons.apartment),
              label: 'Properties',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _DevBadge extends StatelessWidget {
  const _DevBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spacing_2),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: DesignTokens.color_accent_200,
        borderRadius: BorderRadius.circular(DesignTokens.radius_pill),
      ),
      child: const Text(
        'DEV',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          color: DesignTokens.color_accent_900,
        ),
      ),
    );
  }
}
