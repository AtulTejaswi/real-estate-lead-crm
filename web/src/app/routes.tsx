import type { RouteObject } from 'react-router';
import { Navigate } from 'react-router';
import { SignInPage } from '../features/auth/SignInPage';
import {
  FollowUpsPage,
  HomePage,
  LeadsPage,
  PropertiesPage,
  ReportsPage,
  SettingsPage,
  VisitsPage,
} from '../features/shell/ShellPages';
import { AppLayout } from './AppLayout';
import { NotFoundPage } from './NotFoundPage';

export const routes: RouteObject[] = [
  {
    path: '/',
    element: <AppLayout />,
    children: [
      { index: true, element: <Navigate to="/home" replace /> },
      { path: 'sign-in', element: <SignInPage /> },
      { path: 'home', element: <HomePage /> },
      { path: 'leads', element: <LeadsPage /> },
      { path: 'follow-ups', element: <FollowUpsPage /> },
      { path: 'visits', element: <VisitsPage /> },
      { path: 'properties', element: <PropertiesPage /> },
      { path: 'reports', element: <ReportsPage /> },
      { path: 'settings', element: <SettingsPage /> },
      { path: '*', element: <NotFoundPage /> },
    ],
  },
];
