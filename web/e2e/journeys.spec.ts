import { readFile } from 'node:fs/promises';
import { expect, test, type Locator, type Page } from '@playwright/test';
import { totp } from './totp';

test.describe.configure({ mode: 'serial' });

const ADMIN_EMAIL = process.env.E2E_ADMIN_EMAIL ?? 'admin@acme-e2e.com';
const ADMIN_PASSWORD = process.env.E2E_ADMIN_PASSWORD ?? 'E2E-Admin-Passphrase-2026!';
const AGENT_PASSWORD = 'Agent-Passphrase-2026!';
const RUN = `${Date.now().toString(36)}${Math.floor(Math.random() * 1000)}`;

let adminRecoveryCodes: string[] = [];
let agentEmail = '';
let managerEmail = '';

async function signIn(page: Page, email: string, password: string) {
  // Normal sign-in asks for email and password only.
  await page.getByLabel('Email').fill(email);
  await page.getByLabel('Password').fill(password);
  await page.getByRole('button', { name: 'Sign in' }).click();
}

async function signInAs(page: Page, email: string, password: string) {
  await page.goto('/sign-in');
  await signIn(page, email, password);
  await expect(page.getByRole('heading', { level: 1, name: 'Home' })).toBeVisible();
}

async function signInAdminWithRecoveryCode(page: Page, recoveryCode: string | undefined) {
  if (!recoveryCode) {
    throw new Error('Journey 1 must run first and capture the Admin recovery codes');
  }
  await page.goto('/sign-in');
  await signIn(page, ADMIN_EMAIL, ADMIN_PASSWORD);
  await expect(
    page.getByRole('heading', { level: 1, name: 'Two-factor verification' }),
  ).toBeVisible();
  await page.getByRole('button', { name: 'Use a recovery code' }).click();
  await page.getByLabel('Recovery code').fill(recoveryCode);
  await page.getByRole('button', { name: 'Verify' }).click();
  await expect(page.getByRole('heading', { level: 1, name: 'Home' })).toBeVisible();
}

async function goTo(page: Page, label: string) {
  await page
    .getByRole('navigation', { name: 'Main' })
    .getByRole('link', { name: label, exact: true })
    .click();
}

/** A status message. Pages can also show a temporary loading status at the same time. */
function status(page: Page, text: string): Locator {
  return page.getByRole('status').filter({ hasText: text });
}

function uniquePhone(): string {
  return `98${Math.floor(10000000 + Math.random() * 89999999)}`;
}

function localDateTime(daysFromToday: number, hour: number, minute = 0): string {
  const date = new Date();
  date.setDate(date.getDate() + daysFromToday);
  date.setHours(hour, minute, 0, 0);
  const pad = (value: number) => String(value).padStart(2, '0');
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}T${pad(hour)}:${pad(minute)}`;
}

async function selectLead(select: Locator, leadName: string) {
  const value = await select.locator('option', { hasText: leadName }).first().getAttribute('value');
  if (!value) {
    throw new Error(`Lead option not found: ${leadName}`);
  }
  await select.selectOption(value);
}

async function addLead(page: Page, name: string, phone: string) {
  await page.getByRole('button', { name: 'Add lead' }).click();
  const form = page.getByRole('form', { name: 'Add lead' });
  const source = form.locator('select[name="sourceId"]');
  await expect(source).not.toHaveValue('');
  await form.locator('input[name="name"]').fill(name);
  await form.locator('input[name="phone"]').fill(phone);
  await form.getByRole('button', { name: 'Save lead' }).click();
  await expect(status(page, 'Lead saved.')).toBeVisible();
}

async function inviteUser(
  page: Page,
  name: string,
  email: string,
  role: 'ADMIN' | 'MANAGER' | 'AGENT',
  teamName?: string,
) {
  await page.getByRole('link', { name: 'Users' }).click();
  await expect(page.getByRole('heading', { level: 1, name: 'Users' })).toBeVisible();
  await page.getByRole('button', { name: 'Invite user' }).click();
  const form = page.getByRole('form', { name: 'Invite user' });
  await form.getByLabel('Name').fill(name);
  await form.getByLabel('Email').fill(email);
  await form.getByLabel('Role').selectOption(role);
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
  void email;
  const url = new URL(activationLink);
  await page.goto(`${url.pathname}${url.search}`);
  await expect(page.getByRole('heading', { level: 1, name: 'Activate account' })).toBeVisible();
  await page.getByLabel('New password').fill(AGENT_PASSWORD);
  await page.getByLabel('Confirm password').fill(AGENT_PASSWORD);
  // Accepting the invitation sets the password, starts the session and lands on Home.
  await page.getByRole('button', { name: 'Activate account' }).click();
  await expect(page.getByRole('heading', { level: 1, name: 'Home' })).toBeVisible();
}

test('journey 1: first Admin enrols MFA, configures a team, invites users and the users sign in', async ({
  page,
  browser,
}) => {
  const teamName = `Sales ${RUN}`;
  agentEmail = `agent-${RUN}@acme-e2e.com`;
  managerEmail = `manager-${RUN}@acme-e2e.com`;

  await page.goto('/');
  await expect(page).toHaveURL(/\/sign-in$/);
  await signIn(page, ADMIN_EMAIL, ADMIN_PASSWORD);

  // First run: password only. No forced MFA screen for a new Admin.
  await expect(page.getByRole('heading', { level: 1, name: 'Home' })).toBeVisible();

  // Optional MFA stays available and still works: turn it on from Help > Security.
  await goTo(page, 'Help');
  await page.getByRole('link', { name: 'Set up two-factor authentication' }).click();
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

  // Configure a team.
  await page.getByRole('link', { name: 'Teams' }).click();
  await expect(page.getByRole('heading', { level: 1, name: 'Teams' })).toBeVisible();
  await page.getByLabel('Team name').fill(teamName);
  await page.getByRole('button', { name: 'Create team' }).click();
  await expect(page.getByLabel(`Team name ${teamName}`)).toHaveValue(teamName);

  // Invite an Agent and a Manager into the new team.
  const agentLink = await inviteUser(page, `Agent ${RUN}`, agentEmail, 'AGENT', teamName);
  const agentContext = await browser.newContext();
  const agentPage = await agentContext.newPage();
  await activateAndSignIn(agentPage, agentLink, agentEmail);
  await agentContext.close();

  const managerLink = await inviteUser(page, `Manager ${RUN}`, managerEmail, 'MANAGER', teamName);
  const managerContext = await browser.newContext();
  const managerPage = await managerContext.newPage();
  await activateAndSignIn(managerPage, managerLink, managerEmail);
  await managerContext.close();
});

test('journey 2: agent adds a lead, sees a duplicate warning and schedules a follow-up', async ({
  page,
}) => {
  const leadName = `Journey Two ${RUN}`;
  const duplicateName = `Journey Two Dup ${RUN}`;
  const phone = uniquePhone();

  await signInAs(page, agentEmail, AGENT_PASSWORD);
  await goTo(page, 'Leads');
  await expect(page.getByRole('heading', { level: 1, name: 'Leads' })).toBeVisible();

  await addLead(page, leadName, phone);

  // The same phone number again shows a warning. The agent chooses to save anyway.
  await page.getByRole('button', { name: 'Add lead' }).click();
  const form = page.getByRole('form', { name: 'Add lead' });
  await form.locator('input[name="name"]').fill(duplicateName);
  await form.locator('input[name="phone"]').fill(phone);
  await form.getByRole('button', { name: 'Save lead' }).click();
  const warning = form.getByRole('alert');
  await expect(warning).toContainText('A possible duplicate exists');
  await expect(warning).toContainText(leadName);
  await form.getByRole('button', { name: 'Save anyway' }).click();
  await expect(status(page, 'Lead saved.')).toBeVisible();

  // Schedule a follow-up for the original lead.
  await goTo(page, 'Follow-ups');
  await expect(page.getByRole('heading', { level: 1, name: 'Follow-ups' })).toBeVisible();
  const scheduleForm = page.getByRole('form', { name: 'Schedule follow-up' });
  await selectLead(scheduleForm.locator('select[name="leadId"]'), leadName);
  await scheduleForm.locator('select[name="type"]').selectOption('CALL');
  await scheduleForm.locator('input[name="dueAt"]').fill(localDateTime(2, 10));
  await scheduleForm.locator('textarea[name="notes"]').fill('Journey 2 follow-up call');
  await scheduleForm.getByRole('button', { name: 'Schedule follow-up' }).click();
  await expect(status(page, 'Follow-up scheduled.')).toBeVisible();

  await page
    .getByRole('group', { name: 'Follow-up view' })
    .getByRole('button', { name: 'Upcoming' })
    .click();
  const row = page.locator('tr', { hasText: leadName });
  await expect(row).toBeVisible();
  await expect(row).toContainText('CALL');
  await expect(row).toContainText('OPEN');
});

test('journey 3: follow-up completed, visit scheduled, outcome recorded and lead Converted', async ({
  page,
}) => {
  const leadName = `Journey Two ${RUN}`;

  await signInAs(page, agentEmail, AGENT_PASSWORD);

  // Complete the follow-up and schedule the next one.
  await goTo(page, 'Follow-ups');
  await expect(page.getByRole('heading', { level: 1, name: 'Follow-ups' })).toBeVisible();
  await page
    .getByRole('group', { name: 'Follow-up view' })
    .getByRole('button', { name: 'Upcoming' })
    .click();
  const row = page.locator('tr', { hasText: leadName });
  await expect(row).toContainText('OPEN');
  await row.getByRole('button', { name: 'Complete' }).click();
  const completeForm = page.getByRole('form', { name: 'Complete follow-up' });
  await completeForm.locator('input[name="outcome"]').fill('Interested, wants a site visit');
  await completeForm.locator('textarea[name="outcomeNote"]').fill('Spoke on call');
  await completeForm.locator('input[name="scheduleNext"]').check();
  await completeForm.locator('select[name="nextType"]').selectOption('CALL');
  await completeForm.locator('input[name="nextDueAt"]').fill(localDateTime(2, 10));
  await completeForm.getByRole('button', { name: 'Complete task' }).click();
  await expect(status(page, 'Follow-up completed. The next follow-up is scheduled.')).toBeVisible();

  // Schedule a site visit and record the outcome.
  await goTo(page, 'Visits');
  await expect(page.getByRole('heading', { level: 1, name: 'Visits' })).toBeVisible();
  const visitForm = page.getByRole('form', { name: 'Schedule site visit' });
  await selectLead(visitForm.locator('select[name="leadId"]'), leadName);
  const agentSelect = visitForm.locator('select[name="agentId"]');
  await expect(agentSelect).toBeVisible();
  await expect(agentSelect).not.toHaveValue('');
  await visitForm.locator('input[name="scheduledAt"]').fill(localDateTime(1, 11));
  await visitForm.locator('input[name="location"]').fill('Journey 3 site, Pune');
  await visitForm.getByRole('button', { name: 'Schedule visit' }).click();
  await expect(status(page, 'Site visit scheduled.')).toBeVisible();

  const visitRow = page.locator('tr', { hasText: leadName });
  await expect(visitRow).toContainText('SCHEDULED');
  await expect(visitRow).toContainText('Journey 3 site, Pune');
  await visitRow.getByRole('button', { name: 'Record outcome' }).click();
  const outcomeForm = page.getByRole('form', { name: 'Record visit outcome' });
  await outcomeForm.locator('select[name="outcome"]').selectOption('COMPLETED');
  await outcomeForm.locator('textarea[name="feedback"]').fill('Liked the site');
  await outcomeForm.getByRole('button', { name: 'Save outcome' }).click();
  await expect(status(page, 'Visit outcome recorded.')).toBeVisible();
  await expect(page.locator('tr', { hasText: leadName })).toContainText('COMPLETED');
  await expect(page.locator('tr', { hasText: leadName })).toContainText('Liked the site');

  // Convert the lead and check the timeline.
  await goTo(page, 'Leads');
  await expect(page.getByRole('heading', { level: 1, name: 'Leads' })).toBeVisible();
  await page.getByRole('link', { name: leadName, exact: true }).click();
  await expect(page.getByRole('heading', { level: 1 })).toContainText(leadName);
  const stageForm = page.getByRole('form', { name: 'Change stage' });
  await stageForm.locator('select[name="stageId"]').selectOption({ label: 'Converted' });
  await stageForm.getByRole('button', { name: 'Change stage' }).click();
  await expect(status(page, 'Stage changed.')).toBeVisible();
  await expect(page.locator('.lead-detail-page')).toContainText('Stage: Converted');

  const timeline = page.getByRole('list', { name: 'Lead timeline' });
  for (const type of [
    'FOLLOW_UP_CREATED',
    'FOLLOW_UP_COMPLETED',
    'VISIT_SCHEDULED',
    'VISIT_OUTCOME',
    'STAGE_CHANGED',
  ]) {
    await expect(timeline).toContainText(type);
  }
});

test('journey 4: lead is marked Lost with a lost reason and a Manager reopens it', async ({
  page,
  browser,
}) => {
  const leadName = `Journey Four ${RUN}`;

  await signInAs(page, agentEmail, AGENT_PASSWORD);
  await goTo(page, 'Leads');
  await expect(page.getByRole('heading', { level: 1, name: 'Leads' })).toBeVisible();
  await addLead(page, leadName, uniquePhone());
  await page.getByRole('link', { name: 'Open the lead' }).click();
  await expect(page.getByRole('heading', { level: 1 })).toContainText(leadName);

  let stageForm = page.getByRole('form', { name: 'Change stage' });
  await stageForm.locator('select[name="stageId"]').selectOption({ label: 'Lost' });
  await stageForm.locator('select[name="lostReasonId"]').selectOption({ label: 'Budget mismatch' });
  await stageForm.getByRole('button', { name: 'Change stage' }).click();
  await expect(status(page, 'Stage changed.')).toBeVisible();
  await expect(page.locator('.lead-detail-page')).toContainText('Stage: Lost');

  const managerContext = await browser.newContext();
  const managerPage = await managerContext.newPage();
  await signInAs(managerPage, managerEmail, AGENT_PASSWORD);
  await goTo(managerPage, 'Leads');
  await expect(managerPage.getByRole('heading', { level: 1, name: 'Leads' })).toBeVisible();
  await managerPage.getByRole('link', { name: leadName, exact: true }).click();
  await expect(managerPage.getByRole('heading', { level: 1 })).toContainText(leadName);

  stageForm = managerPage.getByRole('form', { name: 'Change stage' });
  await stageForm.locator('select[name="stageId"]').selectOption({ label: 'Interested' });
  await stageForm.locator('input[name="reason"]').fill('Client budget approved');
  await stageForm.getByRole('button', { name: 'Change stage' }).click();
  await expect(status(managerPage, 'Stage changed.')).toBeVisible();
  await expect(managerPage.locator('.lead-detail-page')).toContainText('Stage: Interested');
  await expect(managerPage.getByRole('list', { name: 'Lead timeline' })).toContainText('REOPENED');
  await managerContext.close();
});

test('journey 5: property CRUD and a lead file upload, download and delete', async ({ page }) => {
  const propertyName = `Journey Five Property ${RUN}`;
  const updatedPropertyName = `${propertyName} Updated`;
  const leadName = `Journey Four ${RUN}`;
  const fileName = `e2e-note-${RUN}.pdf`;
  const fileBytes = Buffer.from(`%PDF-1.4\n% E2E ${RUN}\n%%EOF\n`);

  // A Manager creates, reads, updates and archives a property.
  await signInAs(page, managerEmail, AGENT_PASSWORD);
  await goTo(page, 'Properties');
  await expect(page.getByRole('heading', { level: 1, name: 'Properties' })).toBeVisible();
  const addForm = page.getByRole('form', { name: 'Add property' });
  await addForm.getByLabel('Name').fill(propertyName);
  await addForm.getByLabel('Location').fill('Baner, Pune');
  await addForm.getByLabel('Status').selectOption('PLANNED');
  await addForm.getByLabel('Price min').fill('5000000');
  await addForm.getByLabel('Price max').fill('7500000');
  await addForm.getByLabel('Currency').fill('INR');
  await addForm.getByLabel('Notes').fill('E2E property');
  await addForm.getByRole('button', { name: 'Add property' }).click();
  await expect(status(page, 'Property created.')).toBeVisible();

  await page.getByRole('link', { name: propertyName, exact: true }).click();
  await expect(page.getByRole('heading', { level: 1 })).toHaveText(propertyName);
  const detail = page.locator('.property-detail-page');
  await expect(detail).toContainText('PLANNED');
  await expect(detail).toContainText('Baner, Pune');
  await expect(detail).toContainText('5000000');
  await expect(detail).toContainText('E2E property');

  const editForm = page.getByRole('form', { name: 'Edit property' });
  await editForm.getByLabel('Name').fill(updatedPropertyName);
  await editForm.getByLabel('Location').fill('Kothrud, Pune');
  await editForm.getByLabel('Status').selectOption('READY');
  await editForm.getByLabel('Price max').fill('8000000');
  await editForm.getByLabel('Notes').fill('Updated by E2E');
  await editForm.getByRole('button', { name: 'Save property' }).click();
  await expect(status(page, 'Property updated.')).toBeVisible();
  await expect(page.getByRole('heading', { level: 1 })).toHaveText(updatedPropertyName);
  await expect(detail).toContainText('READY');
  await expect(detail).toContainText('Kothrud, Pune');
  await expect(detail).toContainText('Updated by E2E');

  await goTo(page, 'Properties');
  await expect(page.getByRole('heading', { level: 1, name: 'Properties' })).toBeVisible();
  const propertyRow = page.locator('tr', { hasText: updatedPropertyName });
  await expect(propertyRow).toContainText('READY');
  await propertyRow.getByRole('button', { name: 'Archive' }).click();
  await expect(status(page, 'Property archived.')).toBeVisible();
  await expect(page.getByRole('link', { name: updatedPropertyName, exact: true })).toHaveCount(0);

  // An Agent uploads a file to a lead, downloads the signed file and deletes it.
  await signInAs(page, agentEmail, AGENT_PASSWORD);
  await goTo(page, 'Leads');
  await expect(page.getByRole('heading', { level: 1, name: 'Leads' })).toBeVisible();
  await page.getByRole('link', { name: leadName, exact: true }).click();
  await expect(page.getByRole('heading', { level: 1 })).toContainText(leadName);

  const uploadForm = page.getByRole('form', { name: 'Upload attachment' });
  await uploadForm.locator('input[type="file"]').setInputFiles({
    name: fileName,
    mimeType: 'application/pdf',
    buffer: fileBytes,
  });
  await uploadForm.getByRole('button', { name: 'Upload' }).click();
  await expect(status(page, 'Attachment uploaded.')).toBeVisible();
  const attachmentList = page.getByRole('list', { name: 'Lead attachments' });
  const attachmentItem = attachmentList.locator('li', { hasText: fileName });
  await expect(attachmentItem).toContainText('application/pdf');
  await expect(attachmentItem).toContainText('CLEAN');

  const downloadPromise = page.waitForEvent('download');
  await attachmentItem.getByRole('button', { name: 'Download' }).click();
  const download = await downloadPromise;
  expect(download.suggestedFilename()).toBe(fileName);
  const downloadedPath = await download.path();
  expect(await readFile(downloadedPath, 'utf8')).toBe(fileBytes.toString('utf8'));

  await attachmentItem.getByRole('button', { name: 'Delete' }).click();
  await expect(status(page, 'Attachment deleted.')).toBeVisible();
  await expect(attachmentList.locator('li', { hasText: fileName })).toHaveCount(0);
  await expect(page.getByText('No attachments uploaded in this session.')).toBeVisible();
});

test('journey 6: CSV import keeps good rows, reports bad rows and skips duplicates', async ({
  page,
}) => {
  const recoveryCode = adminRecoveryCodes[1];
  if (!recoveryCode) {
    throw new Error('Journey 1 must run first and capture the Admin recovery codes');
  }
  const dupLeadName = `Import Dup ${RUN}`;
  const dupPhone = uniquePhone();
  const goodName = `Import Good ${RUN}`;
  const secondName = `Import Second ${RUN}`;
  const goodPhone = uniquePhone();
  const secondPhone = uniquePhone();

  // The Admin signs in with a recovery code and adds one lead so the CSV can have a duplicate.
  await page.goto('/sign-in');
  await signIn(page, ADMIN_EMAIL, ADMIN_PASSWORD);
  await expect(
    page.getByRole('heading', { level: 1, name: 'Two-factor verification' }),
  ).toBeVisible();
  await page.getByRole('button', { name: 'Use a recovery code' }).click();
  await page.getByLabel('Recovery code').fill(recoveryCode);
  await page.getByRole('button', { name: 'Verify' }).click();
  await expect(page.getByRole('heading', { level: 1, name: 'Home' })).toBeVisible();

  await goTo(page, 'Leads');
  await expect(page.getByRole('heading', { level: 1, name: 'Leads' })).toBeVisible();
  await addLead(page, dupLeadName, dupPhone);

  await goTo(page, 'Import');
  await expect(page.getByRole('heading', { level: 1, name: 'Import leads' })).toBeVisible();
  const csv = [
    'name,phone,email,location',
    `${goodName},${goodPhone},good-${RUN}@acme-e2e.com,Pune`,
    `Bad Row ${RUN},123,,Pune`,
    `Dup Row ${RUN},${dupPhone},,Pune`,
    `${secondName},${secondPhone},,Mumbai`,
  ].join('\n');
  await page.getByLabel('CSV file').setInputFiles({
    name: 'leads.csv',
    mimeType: 'text/csv',
    buffer: Buffer.from(csv),
  });
  await page
    .getByRole('form', { name: 'Upload CSV' })
    .getByRole('button', { name: 'Upload CSV' })
    .click();
  await expect(status(page, 'CSV uploaded')).toBeVisible();

  const mappingForm = page.getByRole('form', { name: 'Map columns' });
  await expect(mappingForm.getByLabel('Column name')).toHaveValue('name');
  await expect(mappingForm.getByLabel('Column phone')).toHaveValue('phone');
  await mappingForm.getByRole('button', { name: 'Save mapping' }).click();
  await expect(status(page, 'Column mapping saved.')).toBeVisible();

  await page.getByRole('button', { name: 'Validate rows' }).click();
  await expect(status(page, 'Rows validated.')).toBeVisible();
  const result = page.getByLabel('Validation result');
  await expect(result).toContainText('Valid rows: 3');
  await expect(result).toContainText('error rows: 1');
  await expect(result).toContainText('duplicate rows: 1');
  await expect(page.getByRole('list', { name: 'Row errors' })).toContainText('Row 3');
  await expect(page.getByRole('list', { name: 'Duplicate rows' })).toContainText('Row 4');

  // The CSV has no source column, so the import needs a default source for its rows.
  const importForm = page.getByRole('form', { name: 'Start import' });
  const defaultSource = importForm.locator('select[name="defaultSourceId"]');
  await expect(defaultSource.locator('option')).not.toHaveCount(1);
  await defaultSource.selectOption({ index: 1 });
  await importForm.getByRole('button', { name: 'Start import' }).click();
  await expect(status(page, 'Import completed. Imported 2 leads.')).toBeVisible({ timeout: 30000 });
  await expect(page.getByRole('button', { name: 'Download error file' })).toBeVisible();

  await goTo(page, 'Leads');
  await expect(page.getByRole('heading', { level: 1, name: 'Leads' })).toBeVisible();
  await page.getByRole('form', { name: 'Search leads' }).getByLabel('Search').fill(goodName);
  await page
    .getByRole('form', { name: 'Search leads' })
    .getByRole('button', { name: 'Search' })
    .click();
  await expect(page.getByRole('link', { name: goodName, exact: true })).toBeVisible();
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
  const activationLink = await inviteUser(adminPage, `Cutoff ${RUN}`, agentEmail, 'AGENT');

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

test('journey 8: Admin updates organisation settings and the changes persist', async ({ page }) => {
  const supportContact = `help-${RUN}@acme-e2e.test`;
  const helpText = `E2E onboarding ${RUN}`;

  await signInAdminWithRecoveryCode(page, adminRecoveryCodes[2]);
  await goTo(page, 'Settings');
  await expect(page.getByRole('heading', { level: 1, name: 'Settings' })).toBeVisible();
  let form = page.getByRole('form', { name: 'Organisation settings' });
  await expect(form.getByLabel('Retention months')).toHaveValue('36');

  await form.getByLabel('Retention months').fill('24');
  await form.getByLabel(/Require a lost reason/).check();
  await form.getByLabel('Support contact').fill(supportContact);
  await form.getByLabel('Help text').fill(helpText);
  await form.getByRole('button', { name: 'Save settings' }).click();
  await expect(status(page, 'Settings saved.')).toBeVisible();

  await page.reload();
  await expect(page.getByRole('heading', { level: 1, name: 'Settings' })).toBeVisible();
  form = page.getByRole('form', { name: 'Organisation settings' });
  await expect(form.getByLabel('Retention months')).toHaveValue('24');
  await expect(form.getByLabel(/Require a lost reason/)).toBeChecked();
  await expect(form.getByLabel('Support contact')).toHaveValue(supportContact);
  await expect(form.getByLabel('Help text')).toHaveValue(helpText);
});

test('journey 9: Admin completes an erasure privacy request and the matching lead is erased', async ({
  page,
}) => {
  const leadName = `Erasure Lead ${RUN}`;
  const phone = uniquePhone();

  await signInAdminWithRecoveryCode(page, adminRecoveryCodes[3]);
  await goTo(page, 'Leads');
  await expect(page.getByRole('heading', { level: 1, name: 'Leads' })).toBeVisible();
  await addLead(page, leadName, phone);

  await goTo(page, 'Settings');
  await expect(page.getByRole('heading', { level: 1, name: 'Settings' })).toBeVisible();
  const requestForm = page.getByRole('form', { name: 'New privacy request' });
  await requestForm.getByLabel('Type').selectOption('ERASURE');
  await requestForm.getByLabel('Subject name').fill(leadName);
  await requestForm.getByLabel('Subject phone').fill(phone);
  await requestForm.getByLabel('Details').fill('E2E erasure request');
  await requestForm.getByRole('button', { name: 'Create privacy request' }).click();
  await expect(status(page, 'Privacy request created.')).toBeVisible();

  const table = page.getByRole('table', { name: 'Privacy requests' });
  let row = table.locator('tr', { hasText: leadName });
  await expect(row).toContainText('ERASURE');
  await expect(row).toContainText('RECEIVED');
  await row.getByLabel(`Status for ${leadName}`).selectOption('COMPLETED');
  await row.getByLabel(`Outcome for ${leadName}`).fill('Erased by E2E journey');
  await row.getByRole('button', { name: 'Update' }).click();
  await expect(status(page, 'Privacy request updated.')).toBeVisible();
  row = table.locator('tr', { hasText: leadName });
  await expect(row).toContainText('COMPLETED');

  // The matched lead, its files and its history are gone from the lead list.
  await goTo(page, 'Leads');
  await expect(page.getByRole('heading', { level: 1, name: 'Leads' })).toBeVisible();
  const searchForm = page.getByRole('form', { name: 'Search leads' });
  await searchForm.getByLabel('Search').fill(leadName);
  await searchForm.getByRole('button', { name: 'Search' }).click();
  await expect(page.getByRole('link', { name: leadName, exact: true })).toHaveCount(0);
});

test('journey 10: help page shows onboarding and the app-config gate reports updates', async ({
  page,
  browser,
}) => {
  // Public app-config gate: old versions must update, current versions do not.
  const below = await page.request.get('/api/v1/app-config?platform=WEB&version=0.0.1');
  expect(below.status()).toBe(200);
  expect(await below.json()).toMatchObject({
    platform: 'WEB',
    minimumSupportedVersion: '0.1.0',
    updateRequired: true,
  });
  const current = await page.request.get('/api/v1/app-config?platform=WEB&version=0.1.0');
  expect(current.status()).toBe(200);
  expect(await current.json()).toMatchObject({ platform: 'WEB', updateRequired: false });
  const invalid = await page.request.get('/api/v1/app-config?platform=WINDOWS&version=0.1.0');
  expect(invalid.status()).toBe(400);

  // Signed-out visitors can read the account deletion page, but Help needs a session.
  const guestContext = await browser.newContext();
  const guestPage = await guestContext.newPage();
  await guestPage.goto('/account-deletion');
  await expect(
    guestPage.getByRole('heading', { level: 1, name: 'Delete your account' }),
  ).toBeVisible();
  await guestPage.goto('/help');
  await expect(guestPage).toHaveURL(/\/sign-in$/);
  await guestContext.close();

  await signInAs(page, agentEmail, AGENT_PASSWORD);
  await goTo(page, 'Help');
  await expect(page.getByRole('heading', { level: 1, name: 'Help' })).toBeVisible();
  await expect(
    page.getByText('Open Home to see overdue items, tasks due today and upcoming visits.'),
  ).toBeVisible();
  await expect(
    page.getByText('Support contact: Ask your admin for the support contact.'),
  ).toBeVisible();
  await expect(
    page.getByText(/App version 0\.1\.0 \(minimum supported 0\.1\.0, latest 0\.1\.0\)\./),
  ).toBeVisible();
  await expect(page.getByRole('link', { name: 'account deletion' })).toHaveAttribute(
    'href',
    '/account-deletion',
  );

  // The Help page shows the update notice and support details from the app-config response.
  const appConfigRoute = /\/api\/v1\/app-config\?/;
  await page.route(appConfigRoute, (route) =>
    route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify({
        platform: 'WEB',
        minimumSupportedVersion: '0.2.0',
        latestVersion: '0.2.0',
        updateRequired: true,
        updateMessage: 'E2E update required.',
        supportContact: 'help@acme-e2e.test',
        helpUrl: 'https://help.acme-e2e.test',
      }),
    }),
  );
  await page.goto('/help');
  await expect(page.getByRole('heading', { level: 1, name: 'Help' })).toBeVisible();
  await expect(page.getByRole('alert')).toHaveText('E2E update required.');
  await expect(page.getByText('help@acme-e2e.test')).toBeVisible();
  await expect(page.getByRole('link', { name: 'Open the help site' })).toHaveAttribute(
    'href',
    'https://help.acme-e2e.test',
  );
  await page.unroute(appConfigRoute);
});
