import 'package:crm_mobile/features/auth/sign_in_screen.dart';
import 'package:crm_mobile/features/followups/followups_screen.dart';
import 'package:crm_mobile/features/home/home_screen.dart';
import 'package:crm_mobile/features/leads/leads_screen.dart';
import 'package:crm_mobile/features/profile/profile_screen.dart';
import 'package:crm_mobile/features/properties/properties_screen.dart';
import 'package:crm_mobile/features/shell/app_shell.dart';
import 'package:go_router/go_router.dart';

/// Routes for the Phase 1 shell. Mobile navigation: Home, Leads, Follow-ups, Properties, Profile.
/// Auth redirects and deep links are added in Phase 2.
GoRouter createAppRouter({String initialLocation = '/home'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/leads',
                builder: (context, state) => const LeadsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/follow-ups',
                builder: (context, state) => const FollowUpsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/properties',
                builder: (context, state) => const PropertiesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
