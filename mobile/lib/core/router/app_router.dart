import 'package:crm_mobile/features/auth/accept_invitation_screen.dart';
import 'package:crm_mobile/features/auth/auth_storage.dart';
import 'package:crm_mobile/features/auth/forgot_password_screen.dart';
import 'package:crm_mobile/features/auth/mfa_enrol_screen.dart';
import 'package:crm_mobile/features/auth/mfa_screen.dart';
import 'package:crm_mobile/features/auth/sign_in_screen.dart';
import 'package:crm_mobile/features/followups/followups_screen.dart';
import 'package:crm_mobile/features/help/help_screen.dart';
import 'package:crm_mobile/features/home/home_screen.dart';
import 'package:crm_mobile/features/leads/bulk_actions_screen.dart';
import 'package:crm_mobile/features/leads/lead_detail_screen.dart';
import 'package:crm_mobile/features/leads/lead_form_screen.dart';
import 'package:crm_mobile/features/leads/leads_screen.dart';
import 'package:crm_mobile/features/leads/merge_leads_screen.dart';
import 'package:crm_mobile/features/profile/change_password_screen.dart';
import 'package:crm_mobile/features/profile/profile_screen.dart';
import 'package:crm_mobile/features/profile/sessions_screen.dart';
import 'package:crm_mobile/features/properties/properties_screen.dart';
import 'package:crm_mobile/features/properties/property_detail_screen.dart';
import 'package:crm_mobile/features/properties/property_form_screen.dart';
import 'package:crm_mobile/features/saved_views/saved_views_screen.dart';
import 'package:crm_mobile/features/export/export_screen.dart';
import 'package:crm_mobile/features/import/import_screen.dart';
import 'package:crm_mobile/features/shell/app_shell.dart';
import 'package:crm_mobile/features/visits/visits_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const Set<String> _publicRoutes = {
  '/sign-in',
  '/mfa',
  '/mfa-enrol',
  '/forgot-password',
  '/accept-invitation',
};

/// Routes for the mobile shell. Mobile navigation: Home, Leads, Follow-ups, Properties, Profile, and Phase 7 bulk actions, saved views, export, import, merge.
GoRouter createAppRouter({String initialLocation = '/home'}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: sessionSignedIn,
    redirect: (context, state) {
      if (!sessionSignedIn.value &&
          !_publicRoutes.contains(state.matchedLocation)) {
        return '/sign-in';
      }
      return null;
    },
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
        path: '/accept-invitation',
        builder: (context, state) => AcceptInvitationScreen(
          token: state.uri.queryParameters['token'] ?? '',
        ),
      ),
      GoRoute(
        path: '/change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/sessions',
        builder: (context, state) => const SessionsScreen(),
      ),
      GoRoute(path: '/help', builder: (context, state) => const HelpScreen()),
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
        path: '/properties/new',
        builder: (context, state) => const PropertyFormScreen(),
      ),
      GoRoute(
        path: '/properties/:id',
        builder: (context, state) =>
            PropertyDetailScreen(propertyId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: '/properties/:id/edit',
        builder: (context, state) =>
            PropertyFormScreen(propertyId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/visits',
        builder: (context, state) => const VisitsScreen(),
      ),
      GoRoute(
        path: '/bulk-actions',
        builder: (context, state) => const BulkActionsScreen(),
      ),
      GoRoute(
        path: '/merge-leads',
        builder: (context, state) => const MergeLeadsScreen(),
      ),
      GoRoute(
        path: '/saved-views',
        builder: (context, state) => const SavedViewsScreen(),
      ),
      GoRoute(
        path: '/export',
        builder: (context, state) => const ExportScreen(),
      ),
      GoRoute(
        path: '/import',
        builder: (context, state) => const ImportScreen(),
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
          _branch('/bulk-actions', const BulkActionsScreen()),
          _branch('/merge-leads', const MergeLeadsScreen()),
          _branch('/saved-views', const SavedViewsScreen()),
          _branch('/export', const ExportScreen()),
          _branch('/import', const ImportScreen()),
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
