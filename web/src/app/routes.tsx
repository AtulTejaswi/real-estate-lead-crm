import type { RouteObject } from 'react-router';
import { Navigate } from 'react-router';
import { AuditLogPage } from '../features/audit/AuditLogPage';
import { AcceptInvitationPage } from '../features/auth/AcceptInvitationPage';
import { ForgotPasswordPage } from '../features/auth/ForgotPasswordPage';
import { MfaEnrolPage } from '../features/auth/MfaEnrolPage';
import { MfaPage } from '../features/auth/MfaPage';
import { ResetPasswordPage } from '../features/auth/ResetPasswordPage';
import { SignInPage } from '../features/auth/SignInPage';
import { TeamsPage } from '../features/users/TeamsPage';
import { UsersPage } from '../features/users/UsersPage';
import { LeadDetailPage } from '../features/leads/LeadDetailPage';
import { LeadsPage } from '../features/leads/LeadsPage';
import { FollowUpsPage } from '../features/followups/FollowUpsPage';
import { HomePage } from '../features/home/HomePage';
import { ImportPage } from '../features/imports/ImportPage';
import { VisitsPage } from '../features/visits/VisitsPage';
import { PropertiesPage } from '../features/shell/ShellPages';
import { PropertyDetailPage } from '../features/properties/PropertyDetailPage';
import { ReportsPage } from '../features/reports/ReportsPage';
import { SecurityPage } from '../features/security/SecurityPage';
import { SettingsPage } from '../features/settings/SettingsPage';
import { HelpPage } from '../features/help/HelpPage';
import { AccountDeletionPage } from '../features/help/AccountDeletionPage';
import { PrivacyPolicyPage } from '../features/help/PrivacyPolicyPage';
import { AppLayout } from './AppLayout';
import { NotFoundPage } from './NotFoundPage';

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
