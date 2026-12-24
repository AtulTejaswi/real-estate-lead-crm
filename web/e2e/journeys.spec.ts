import { expect, test, type Page } from '@playwright/test';
import { totp } from './totp';

test.describe.configure({ mode: 'serial' });

const ORG_SLUG = process.env.E2E_ORG_SLUG ?? 'e2e-realty';
const ADMIN_EMAIL = process.env.E2E_ADMIN_EMAIL ?? 'admin@acme-e2e.com';
const ADMIN_PASSWORD = process.env.E2E_ADMIN_PASSWORD ?? 'E2E-Admin-Passphrase-2026!';
const AGENT_PASSWORD = 'Agent-Passphrase-2026!';
const RUN = `${Date.now().toString(36)}${Math.floor(Math.random() * 1000)}`;

let adminRecoveryCodes: string[] = [];

async function signIn(page: Page, email: string, password: string) {
  await page.getByLabel('Organisation').fill(ORG_SLUG);
  await page.getByLabel('Email').fill(email);
  await page.getByLabel('Password').fill(password);
  await page.getByRole('button', { name: 'Sign in' }).click();
}

async function inviteAgent(page: Page, name: string, email: string, teamName?: string) {
  await page.getByRole('link', { name: 'Users' }).click();
  await expect(page.getByRole('heading', { level: 1, name: 'Users' })).toBeVisible();
  await page.getByRole('button', { name: 'Invite user' }).click();
  const form = page.getByRole('form', { name: 'Invite user' });
  await form.getByLabel('Name').fill(name);
  await form.getByLabel('Email').fill(email);
  await form.getByLabel('Role').selectOption('AGENT');
  if (teamName) {
    await form.getByLabel('Team').selectOption({ label: teamName });
  }
  await form.getByRole('button', { name: 'Send invitation' }).click();
  const status = page.getByRole('status');
  await expect(status).toContainText('Activation link:');
  const link = await status.getByRole('code').textContent();
  if (!link) {
    throw new Error('Activation link is missing');
  }
  expect(link).toContain('/accept-invitation?token=');
  return link;
}

async function activateAndSignIn(page: Page, activationLink: string, email: string) {
  const url = new URL(activationLink);
  await page.goto(`${url.pathname}${url.search}`);
  await expect(page.getByRole('heading', { level: 1, name: 'Activate account' })).toBeVisible();
  await page.getByLabel('New password').fill(AGENT_PASSWORD);
  await page.getByLabel('Confirm password').fill(AGENT_PASSWORD);
  await page.getByRole('button', { name: 'Activate account' }).click();
  await expect(page.getByRole('status')).toHaveText(
    'Account activated. Sign in with your new password.',
  );
  await page.getByRole('link', { name: 'Go to sign in' }).click();
  await signIn(page, email, AGENT_PASSWORD);
  await expect(page.getByRole('heading', { level: 1, name: 'Home' })).toBeVisible();
}

test('journey 1: first Admin enrols MFA, configures a team, invites a user and the user signs in', async ({
  page,
  browser,
}) => {
  const teamName = `Sales ${RUN}`;
  const agentEmail = `agent-${RUN}@acme-e2e.com`;

  await page.goto('/');
  await expect(page).toHaveURL(/\/sign-in$/);
  await signIn(page, ADMIN_EMAIL, ADMIN_PASSWORD);

  // First run: the Admin must enrol MFA before other pages are available.
  await expect(
    page.getByRole('heading', { level: 1, name: 'Set up two-factor authentication' }),
  ).toBeVisible();
  await page.getByLabel('Current password').fill(ADMIN_PASSWORD);
  await page.getByRole('button', { name: 'Start setup' }).click();
  const secretField = page.getByLabel('Authenticator secret');
  await expect(secretField).not.toHaveValue('');
  const secret = await secretField.inputValue();
  await page.getByLabel('Verification code').fill(totp(secret));
  await page.getByRole('button', { name: 'Confirm' }).click();

  await expect(page.getByText('Save these recovery codes now.')).toBeVisible();
  adminRecoveryCodes = await page
    .getByRole('list', { name: 'Recovery codes' })
    .getByRole('listitem')
    .allTextContents();
  expect(adminRecoveryCodes).toHaveLength(10);
  await page.getByRole('button', { name: 'Continue to CRM' }).click();
  await expect(page.getByRole('heading', { level: 1, name: 'Home' })).toBeVisible();

  // Configure a team (pipeline stage configuration arrives in Phase 3).
  await page.getByRole('link', { name: 'Teams' }).click();
  await expect(page.getByRole('heading', { level: 1, name: 'Teams' })).toBeVisible();
  await page.getByLabel('Team name').fill(teamName);
  await page.getByRole('button', { name: 'Create team' }).click();
  await expect(page.getByLabel(`Team name ${teamName}`)).toHaveValue(teamName);

  // Invite an Agent into the new team.
  const activationLink = await inviteAgent(page, `Agent ${RUN}`, agentEmail, teamName);

  // The invited user accepts the one-time link and signs in.
  const agentContext = await browser.newContext();
  const agentPage = await agentContext.newPage();
  await activateAndSignIn(agentPage, activationLink, agentEmail);
  await agentContext.close();
});

test('journey 7: a deactivated user is cut off on the web', async ({ browser }) => {
  const [recoveryCode] = adminRecoveryCodes;
  if (!recoveryCode) {
    throw new Error('Journey 1 must run first and capture the Admin recovery codes');
  }

  const adminContext = await browser.newContext();
  const adminPage = await adminContext.newPage();
  await adminPage.goto('/sign-in');
  await signIn(adminPage, ADMIN_EMAIL, ADMIN_PASSWORD);
  await expect(
    adminPage.getByRole('heading', { level: 1, name: 'Two-factor verification' }),
  ).toBeVisible();
  await adminPage.getByRole('button', { name: 'Use a recovery code' }).click();
  await adminPage.getByLabel('Recovery code').fill(recoveryCode);
  await adminPage.getByRole('button', { name: 'Verify' }).click();
  await expect(adminPage.getByRole('heading', { level: 1, name: 'Home' })).toBeVisible();

  const agentEmail = `cutoff-${RUN}@acme-e2e.com`;
  const activationLink = await inviteAgent(adminPage, `Cutoff ${RUN}`, agentEmail);

  const agentContext = await browser.newContext();
  const agentPage = await agentContext.newPage();
  await activateAndSignIn(agentPage, activationLink, agentEmail);

  // Admin reloads the directory so the Agent's ACTIVE status is shown, then deactivates them.
  await adminPage.getByRole('link', { name: 'Home' }).click();
  await expect(adminPage.getByRole('heading', { level: 1, name: 'Home' })).toBeVisible();
  await adminPage.getByRole('link', { name: 'Users' }).click();
  const row = adminPage.locator('tr', { hasText: agentEmail });
  await expect(row).toBeVisible();
  await row.getByRole('button', { name: 'Deactivate' }).click();
  await adminPage
    .getByRole('form', { name: 'Deactivate user' })
    .getByRole('button', { name: 'Confirm deactivate' })
    .click();
  await expect(adminPage.locator('tr', { hasText: agentEmail })).toContainText('DEACTIVATED');

  // The live access token is rejected on the next protected navigation.
  await agentPage.getByRole('link', { name: 'Teams' }).click();
  await expect(agentPage).toHaveURL(/\/sign-in$/);
  await expect(agentPage.getByRole('heading', { level: 1, name: 'Sign in' })).toBeVisible();

  // The refresh session is revoked too: a direct protected route also returns to sign in.
  await agentPage.goto('/users');
  await expect(agentPage).toHaveURL(/\/sign-in$/);

  await agentContext.close();
  await adminContext.close();
});
