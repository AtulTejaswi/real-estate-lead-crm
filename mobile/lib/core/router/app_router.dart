import 'package:crm_mobile/features/auth/forgot_password_screen.dart';
import 'package:crm_mobile/features/auth/mfa_enrol_screen.dart';
import 'package:crm_mobile/features/auth/mfa_screen.dart';
import 'package:crm_mobile/features/auth/sign_in_screen.dart';
import 'package:crm_mobile/features/followups/followups_screen.dart';
import 'package:crm_mobile/features/home/home_screen.dart';
import 'package:crm_mobile/features/leads/lead_detail_screen.dart';
import 'package:crm_mobile/features/leads/lead_form_screen.dart';
import 'package:crm_mobile/features/leads/leads_screen.dart';
import 'package:crm_mobile/features/profile/change_password_screen.dart';
import 'package:crm_mobile/features/profile/profile_screen.dart';
import 'package:crm_mobile/features/properties/properties_screen.dart';
import 'package:crm_mobile/features/shell/app_shell.dart';
import 'package:crm_mobile/features/visits/visits_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Routes for the mobile shell. Mobile navigation: Home, Leads, Follow-ups, Properties, Profile.
GoRouter createAppRouter({String initialLocation = '/home'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/mfa',
        builder: (context, state) => MfaScreen(
          mfaToken: state.extra is String ? state.extra! as String : '',
        ),
      ),
      GoRoute(
        path: '/mfa-enrol',
        builder: (context, state) => const MfaEnrolScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/leads/new',
        builder: (context, state) => const LeadFormScreen(),
      ),
      GoRoute(
        path: '/leads/:id',
        builder: (context, state) =>
            LeadDetailScreen(leadId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: '/leads/:id/edit',
        builder: (context, state) =>
            LeadFormScreen(leadId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/visits',
        builder: (context, state) => const VisitsScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          _branch('/home', const HomeScreen()),
          _branch('/leads', const LeadsScreen()),
          _branch('/follow-ups', const FollowUpsScreen()),
          _branch('/properties', const PropertiesScreen()),
          _branch('/profile', const ProfileScreen()),
        ],
      ),
    ],
  );
}

StatefulShellBranch _branch(String path, Widget screen) {
  return StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (context, state) => screen)],
  );
}
