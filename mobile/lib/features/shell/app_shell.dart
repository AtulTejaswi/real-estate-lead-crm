import 'package:crm_mobile/core/theme/tokens.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Real Estate CRM'),
        actions: [
          if (kDebugMode)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: _DevBadge(),
            ),
          IconButton(
            tooltip: 'Sign in',
            icon: const Icon(Icons.login),
            onPressed: () => context.go('/sign-in'),
          ),
        ],
      ),
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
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
        color: DesignTokens.color_semantic_warning_bg,
        border: Border.all(color: DesignTokens.color_semantic_warning_border),
        borderRadius: BorderRadius.circular(DesignTokens.radius_sm),
      ),
      child: const Text(
        'DEV',
        style: TextStyle(
          fontSize: DesignTokens.type_xs_size,
          fontWeight: FontWeight.w600,
          color: DesignTokens.color_semantic_warning_fg,
        ),
      ),
    );
  }
}
