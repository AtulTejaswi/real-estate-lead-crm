import { lazy } from 'react';
import type { RouteObject } from 'react-router';
import { Navigate } from 'react-router';
import { AppLayout } from './AppLayout';

const AcceptInvitationPage = lazy(() =>
  import('../features/auth/AcceptInvitationPage').then((module) => ({
    default: module.AcceptInvitationPage,
  })),
);
const AuditLogPage = lazy(() =>
  import('../features/audit/AuditLogPage').then((module) => ({ default: module.AuditLogPage })),
);
const ForgotPasswordPage = lazy(() =>
  import('../features/auth/ForgotPasswordPage').then((module) => ({
    default: module.ForgotPasswordPage,
  })),
);
const HomePage = lazy(() =>
  import('../features/home/HomePage').then((module) => ({ default: module.HomePage })),
);
const ImportPage = lazy(() =>
  import('../features/imports/ImportPage').then((module) => ({ default: module.ImportPage })),
);
const LeadDetailPage = lazy(() =>
  import('../features/leads/LeadDetailPage').then((module) => ({
    default: module.LeadDetailPage,
  })),
);
const LeadsPage = lazy(() =>
  import('../features/leads/LeadsPage').then((module) => ({ default: module.LeadsPage })),
);
const MfaEnrolPage = lazy(() =>
  import('../features/auth/MfaEnrolPage').then((module) => ({ default: module.MfaEnrolPage })),
);
const MfaPage = lazy(() =>
  import('../features/auth/MfaPage').then((module) => ({ default: module.MfaPage })),
);
const ResetPasswordPage = lazy(() =>
  import('../features/auth/ResetPasswordPage').then((module) => ({
    default: module.ResetPasswordPage,
  })),
);
const SignInPage = lazy(() =>
  import('../features/auth/SignInPage').then((module) => ({ default: module.SignInPage })),
);
const TeamsPage = lazy(() =>
  import('../features/users/TeamsPage').then((module) => ({ default: module.TeamsPage })),
);
const UsersPage = lazy(() =>
  import('../features/users/UsersPage').then((module) => ({ default: module.UsersPage })),
);
const FollowUpsPage = lazy(() =>
  import('../features/followups/FollowUpsPage').then((module) => ({
    default: module.FollowUpsPage,
  })),
);
const VisitsPage = lazy(() =>
  import('../features/visits/VisitsPage').then((module) => ({ default: module.VisitsPage })),
);
const PropertiesPage = lazy(() =>
  import('../features/shell/ShellPages').then((module) => ({ default: module.PropertiesPage })),
);
const PropertyDetailPage = lazy(() =>
  import('../features/properties/PropertyDetailPage').then((module) => ({
    default: module.PropertyDetailPage,
  })),
);
const ReportsPage = lazy(() =>
  import('../features/reports/ReportsPage').then((module) => ({ default: module.ReportsPage })),
);
const SecurityPage = lazy(() =>
  import('../features/security/SecurityPage').then((module) => ({ default: module.SecurityPage })),
);
const SettingsPage = lazy(() =>
  import('../features/settings/SettingsPage').then((module) => ({ default: module.SettingsPage })),
);
const HelpPage = lazy(() =>
  import('../features/help/HelpPage').then((module) => ({ default: module.HelpPage })),
);
const AccountDeletionPage = lazy(() =>
  import('../features/help/AccountDeletionPage').then((module) => ({
    default: module.AccountDeletionPage,
  })),
);
const PrivacyPolicyPage = lazy(() =>
  import('../features/help/PrivacyPolicyPage').then((module) => ({
    default: module.PrivacyPolicyPage,
  })),
);
const NotFoundPage = lazy(() =>
  import('./NotFoundPage').then((module) => ({ default: module.NotFoundPage })),
);

export const routes: RouteObject[] = [
  {
    path: '/',
    element: <AppLayout />,
    children: [
      { index: true, element: <Navigate to="/home" replace /> },
      { path: 'sign-in', element: <SignInPage /> },
      { path: 'forgot-password', element: <ForgotPasswordPage /> },
      { path: 'reset-password', element: <ResetPasswordPage /> },
      { path: 'accept-invitation', element: <AcceptInvitationPage /> },
      { path: 'mfa', element: <MfaPage /> },
      { path: 'mfa-enrol', element: <MfaEnrolPage /> },
      { path: 'users', element: <UsersPage /> },
      { path: 'teams', element: <TeamsPage /> },
      { path: 'audit', element: <AuditLogPage /> },
      { path: 'home', element: <HomePage /> },
      { path: 'leads', element: <LeadsPage /> },
      { path: 'leads/:id', element: <LeadDetailPage /> },
      { path: 'imports', element: <ImportPage /> },
      { path: 'follow-ups', element: <FollowUpsPage /> },
      { path: 'visits', element: <VisitsPage /> },
      { path: 'properties', element: <PropertiesPage /> },
      { path: 'properties/:id', element: <PropertyDetailPage /> },
      { path: 'reports', element: <ReportsPage /> },
      { path: 'security', element: <SecurityPage /> },
      { path: 'settings', element: <SettingsPage /> },
      { path: 'help', element: <HelpPage /> },
      { path: 'account-deletion', element: <AccountDeletionPage /> },
      { path: 'privacy-policy', element: <PrivacyPolicyPage /> },
      { path: '*', element: <NotFoundPage /> },
    ],
  },
];
