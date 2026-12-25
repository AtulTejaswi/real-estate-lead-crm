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
import { VisitsPage } from '../features/visits/VisitsPage';
import { PropertiesPage, ReportsPage, SettingsPage } from '../features/shell/ShellPages';
import { PropertyDetailPage } from '../features/properties/PropertyDetailPage';
import {
  ImportExportPage,
  PrivacyRequestsPage,
  ReportDefsPage,
  RetentionJobsPage,
} from '../features/phase7/Phase7Pages';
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
      { path: 'follow-ups', element: <FollowUpsPage /> },
      { path: 'visits', element: <VisitsPage /> },
      { path: 'properties', element: <PropertiesPage /> },
      { path: 'properties/:id', element: <PropertyDetailPage /> },
      { path: 'export-jobs', element: <ImportExportPage /> },
      { path: 'report-defs', element: <ReportDefsPage /> },
      { path: 'privacy-requests', element: <PrivacyRequestsPage /> },
      { path: 'retention-jobs', element: <RetentionJobsPage /> },
      { path: 'reports', element: <ReportsPage /> },
      { path: 'settings', element: <SettingsPage /> },
      { path: '*', element: <NotFoundPage /> },
    ],
  },
];
