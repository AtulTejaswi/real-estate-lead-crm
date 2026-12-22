# Wireframes and screen states

Status: Phase 0 low-fidelity wireframes for approval. Not visual design. Source: plan section 7. Tokens: `design/tokens.json` (generated CSS and Dart in `design/generated/`).
Rule for every screen (plan 7.2): loading, empty (with next action), error (with retry), success, offline, permission-denied, record-changed (409/412). Forms have unsaved-changes protection.
Mobile navigation: Home, Leads, Follow-ups, Properties, Profile (bottom bar, 5 items). Web: left nav (Home, Leads, Board, Follow-ups, Visits, Properties, Reports [Manager+], Settings [Admin]), top bar with org name, search, user menu.

Common state blocks used below:
- `[LOADING]` skeleton rows/cards, not a blank screen.
- `[EMPTY: message + primary action]`
- `[ERROR: what failed + Retry]`
- `[OFFLINE: "You are offline. Showing saved data." + Retry]`
- `[DENIED: "You do not have access to this." + Back]`
- `[CHANGED: "This record changed since you opened it." Show current version / Reload / Keep my edits as copy]`

---

## 1. Authentication screens (web and mobile)

### 1.1 Sign in
```
Desktop (web)                          Mobile
+--------------------------------+     +--------------------------+
|        [Logo]  Product name    |     |        [Logo]            |
|  Organisation  [____________]  |     | Organisation [_________] |
|  Email         [____________]  |     | Email        [_________] |
|  Password      [________] (o)  |     | Password     [_____] (o) |
|  [ ] Keep me signed in? (n/a)  |     | [ Sign in ]  (48dp)      |
|  [        Sign in        ]     |     | Forgot password?         |
|  Forgot password?              |     | [OFFLINE banner]         |
|  (error slot, generic text)    |     +--------------------------+
+--------------------------------+
```
- Errors: "Sign-in failed. Check your details and try again." (never says which field is wrong or whether the account exists).
- States: LOADING (button spinner), ERROR, OFFLINE (mobile shows banner before submit; web shows connection error), LOCKED ("Too many attempts. Try again in 15 minutes."), SUCCESS (redirect).

### 1.2 MFA challenge
```
Enter the 6-digit code from your authenticator app.
Code [ _ _ _ _ _ _ ]   [ Verify ]
Use a recovery code instead
```
- States: LOADING, ERROR (generic), EXPIRED (challenge expired, sign in again), LOCKED.

### 1.3 Forgot password / reset password
```
Forgot:  Email or username [____________]  [ Send reset link ]
         Always shows: "If an account exists, we sent instructions." (202)
Reset:   New password [________]  rules shown live, common/breached rejected
         Confirm      [________]  [ Set password ]
```
- States: LOADING, SUCCESS message, INVALID/EXPIRED link ("This link is no longer valid. Request a new one."), ERROR.

### 1.4 Accept invitation
```
Welcome, {name}. Set your password to activate your account.
Organisation: {org}   Role: {role}
New password [_______]  Confirm [_______]  [ Activate account ]
```
- States: LOADING (checking token), INVALID/EXPIRED, SUCCESS -> sign in or direct to Home. If Admin: next step is MFA setup (required).

---

## 2. Web console

### 2.1 First-run setup checklist (Admin, web)
```
+--------------------------------------------------------------------+
| Set up your business            Progress 2 / 5                     |
| [x] Business profile (name, logo, timezone, currency)              |
| [ ] Invite your team (at least one Manager or Agent)               |
| [ ] Review pipeline stages                                         |
| [ ] Review lead sources and lost reasons                           |
| [ ] Import leads from CSV (optional)                               |
| [ Skip for now ]                                                   |
+--------------------------------------------------------------------+
```
- Each item opens the target screen and returns with the item ticked. States: LOADING, EMPTY (no organisation data), ERROR, DENIED (non-Admin sees 403 page), OFFLINE.

### 2.2 Home / Dashboard (web and mobile)
```
Home
+----------------------------------------+  +----------------------------+
| OVERDUE (3)   [list first 5, red]      |  | Today's follow-ups         |
| TODAY (5)     [list first 5]           |  | [task, lead, time, Call]   |
+----------------------------------------+  +----------------------------+
| Active leads 128 | New this week 34 | Due today 5 | Overdue 3 | Visits 7 |
+------------------------------------------------------------------------+
| Source chart [table view]   |  Stage chart [table view]               |
| Trend [table view]          |  Agent performance (Manager/Admin)      |
+------------------------------------------------------------------------+
```
- Mobile: Overdue and Today sections first, then counts; agents see own work only.
- Every count and chart point opens the matching lead/task list with the same filter.
- States: LOADING (skeletons), EMPTY ("No leads yet. Add your first lead." + Add lead), ERROR + Retry, OFFLINE (cached counts with "as of" time, no offline edit), DENIED per section, CHANGED (after reload).

### 2.3 Lead list (web and mobile)
```
Leads   [ + Add lead ]                         Saved: [All open v] [Save as...]
[ Search name, phone, email, number       ]  [Filter v]  [Sort v]
Chips: Stage: Open x  Source: Any x  Assigned: Me x  Priority: Any x
+--------------------------------------------------------------------------+
| [ ] Name            Phone         Stage       Source   Agent   Next follow |  (web only: checkbox + bulk bar)
| [ ] Asha Sharma     +91 98...     Contacted   Portal   Riya    22 Dec 10:00|
| [ ] ...                                                                   |
+--------------------------------------------------------------------------+
Page 1 of 20  [<] [1] [2] ... [>]
```
- Web bulk bar (Admin/Manager): Assign, Change stage, Tag, Export (if permitted), Archive — with confirmation and per-record results.
- Mobile: list cards, FAB "Add lead", filter sheet, pull to refresh, no bulk actions.
- States: LOADING, EMPTY ("No leads match. Clear filters" or "Add your first lead"), ERROR, OFFLINE (cached list + banner), DENIED (role without lead.read does not see the nav item), CHANGED (list refreshes after another user's edit).

### 2.4 Lead board (web, PIPE-07)
```
Board                     [ + Add lead ]   View: [Board | List]
+-----------+ +-----------+ +-----------+ +-----------+ +-----------+
| New (12)  | | Contacted | | Interested| | Negotiation| | Converted |
| [card]    | | [card]    | | [card]    | | [card]    | | [card]    |
| Name      | | Name      | | Name      | | Name      | | Name      |
| Agent     | | Agent     | | Agent     | | Agent     | | Agent     |
| [Move to v]| | [Move to v]| | [Move to v]| | [Move to v]| | [Move to v]|
+-----------+ +-----------+ +-----------+ +-----------+ +-----------+
```
- "Move to" is a keyboard-accessible menu (no drag-and-drop dependency). Moving to Won/Lost asks for a reason if required.
- Stage with zero cards shows an empty drop area. LOADING columns, ERROR, OFFLINE, DENIED, CHANGED after concurrent move (412 card notice).

### 2.5 Add / edit lead (web and mobile)
```
+-- Add lead ------------------------------------------+
| Name *   [____________________]   Duplicate warning   |
| Phone *  [+91 ______________]     inline, see note   |
| Source * [Select v]                                   |
| [ ] Do not contact                                    |
| v More details (collapsible)                          |
|   Alternate phone, Email, Location, Property type,    |
|   Budget min/max, Priority, BHK, Area, Purpose,       |
|   Possession timeline, Tags, Notes, Consent           |
|   (Assigned to: Admin/Manager only)                   |
|                                                       |
| [Cancel]                              [Save lead]     |
+-------------------------------------------------------+
```
- Duplicate check on blur of phone/email: "A lead with this phone already exists." If the duplicate is in the user's scope, show name/agent and "Open existing". Never shows details outside scope (LEAD-05).
- Save requires `Idempotency-Key`; double-tap cannot create two leads.
- States: LOADING (edit), ERROR per field inline, UNSAVED-CHANGES dialog on leave, OFFLINE (Save disabled on mobile, draft kept in memory; message "Editing needs a connection"), DENIED (agent cannot change assigned fields), CHANGED (412 banner: Reload / Save as new).

### 2.6 Lead detail (web and mobile)
```
<- Leads            Asha Sharma  #L-000123  [Priority High] [Stage: Contacted v]
+----------------------------------------------------------------------------+
| [ Call ] [ WhatsApp ] [ Change stage ] [ Schedule follow-up ] [ ... ]      |
| Phone, email, location, budget, requirement, source, agent, consent        |
+----------------------------------------------------------------------------+
| Tabs: Timeline | Details | Follow-ups | Visits | Files | Properties        |
| Timeline entries: icon, type, summary, actor, time; note correction keeps  |
| earlier version; cursor "Load more"                                        |
+----------------------------------------------------------------------------+
```
- Call/WhatsApp buttons disabled or warned when do-not-contact or consent REFUSED/WITHDRAWN. After return, prompt: "Log outcome? Called / No answer / Not interested / Skip". Nothing logged without confirm (LEAD-11).
- Permanent delete visible to Admin only, with reason dialog. Archive/restore for Admin/Manager.
- States: LOADING, ERROR, OFFLINE (cached detail read-only, "Changes need a connection"), DENIED/404 ("Lead not found" for out of scope), CHANGED (stage/assign/edit conflict banner).

### 2.7 Import wizard (web, LEAD-06)
```
Step 1 Upload CSV      [Choose file]  template download  (limit: 50,000 rows, 10 MB)
Step 2 Map columns     CSV column -> Lead field (Name, Phone, Email, Source, ...)
                       required fields marked, auto-guess shown
Step 3 Validate        Rows: 50,000  Valid: 49,120  Errors: 700  Duplicates: 180
                       [Download preview errors]   sample errors table
Step 4 Preview         duplicates: "Skip / Update? (skip by default)" -> confirm
Step 5 Result          Imported: 48,940  Skipped duplicates: 180  Errors: 880
                       [Download error report] [View imported leads]
```
- Runs as background job after Commit; progress bar with resume-safe polling; cancel before commit.
- States: LOADING/UPLOADING (progress), EMPTY (empty file), ERROR (bad encoding, too large, wrong type), OFFLINE (upload disabled), DENIED (non-Admin), CONFLICT (same Idempotency-Key returns same job), job FAILED shows reason + error file.

### 2.8 Follow-ups (web and mobile)
```
Follow-ups       [ + New follow-up ]
Tabs: Overdue (3) | Today (5) | Upcoming (12)
+--------------------------------------------------------------------------+
| [card] Due 22 Dec 10:00  Asha Sharma  #L-000123  Call  "Discuss budget" |
|        [Complete] [Reschedule] [Cancel] [Open lead]                     |
+--------------------------------------------------------------------------+
```
- Complete asks for outcome and then offers "Schedule next follow-up" (TASK-04, prefilled +3 days / +1 week options).
- Reschedule: date + time picker (org timezone), reason optional. Cancel: reason required.
- Past due time on create needs confirmation. States: LOADING, EMPTY, ERROR, OFFLINE (read-only cached), DENIED, CHANGED.

### 2.9 Site visits (web and mobile)
```
Visits [ + Schedule visit ]
Tabs: Upcoming | Past
+--------------------------------------------------------------------------+
| [card] 24 Dec 11:00  Asha Sharma  Property: Green Heights  Agent: Riya   |
|        [Record outcome] [Reschedule] [Open lead]                         |
+--------------------------------------------------------------------------+
Schedule: Lead * | Property (optional) | Date/time * | Location | Agent *
          Overlap warning: "Riya has another visit 11:00-12:00."
Outcome:  ( ) Completed  ( ) No-show  ( ) Cancelled  ( ) Rescheduled  Feedback [ ]
```
- States: LOADING, EMPTY ("No visits scheduled"), ERROR, OFFLINE, DENIED, CHANGED, weight warning non-blocking with confirm.

### 2.10 Properties (web and mobile)
```
Properties [ + Add property ]    [Search ________] [Type v] [Status v]
+--------------------------------------------------------------------------+
| Green Heights  | Apartment | Whitefield | 45L - 1.2Cr | Ready | RERA... |
| [Open]                                                                   |
+--------------------------------------------------------------------------+
Detail: header fields, notes, linked leads (list, link to lead), visits.
Admin/Manager: [Edit] [Archive]. Agents: read only.
```
- States: LOADING, EMPTY, ERROR, OFFLINE (cached), DENIED for write actions, CHANGED.

### 2.11 Users and teams (web, Admin; Manager sees own team read-only)
```
Users [ + Invite user ]
Name | Email | Role | Team | Status | Actions
Riya | riya@.. | Agent | Team A | Active | [Edit] [Reset link] [Deactivate]
Deactivate dialog: "Reassign 14 open leads and 3 tasks to [select agent v] (required)"
Teams: list + [ + Add team ] [Edit] [Delete disabled if members]
```
- Invite shows one-time activation link if email is not configured.
- States: LOADING, EMPTY, ERROR, OFFLINE, DENIED, CHANGED. Last active Admin: Deactivate disabled with reason text.

### 2.12 Pipeline and lists configuration (web, Admin)
```
Stages (drag handle + Up/Down buttons)  [ + Add stage ]
Order | Name | Category | Active | Requires lost reason
1     | New  | OPEN     | [x]    | -
...
9     | Lost | LOST     | [x]    | [x]
Disable stage with leads: "Move 23 leads to [Select target stage v] before disabling."
Tabs: Stages | Sources | Lost reasons | Property types | Tags
```
- States: LOADING, EMPTY, ERROR, OFFLINE, DENIED, CHANGED (order conflict shows reload).

### 2.13 Reports (web, all roles within scope)
```
Reports          Period [1 Dec - 31 Dec v]  [Download CSV]  (if permitted)
Tabs: Overview | By source | By stage | Trend | Conversion | Agents
Chart (SVG bars/lines) + "Show table" toggle under each chart
Click number/bar -> Lead list page with the same filter; count badge equals list total
```
- States: LOADING, EMPTY ("No data in this period"), ERROR, OFFLINE, DENIED per scope, CHANGED (recompute on filter change).
- Charts always have a table alternative (8.3). No colour-only meaning.

### 2.14 Audit log, privacy requests, settings (web, Admin)
```
Audit log:  filters [date] [actor] [action]  table: time | actor | action | entity | IP | details
            cursor paging, export not offered, read-only.
Privacy requests: list + [New request]
  Type: Access / Export / Correction / Erasure / Do not contact / Grievance / Nomination
  Subject name, phone/email, details, due date, status, outcome
Settings tabs: Business profile (name, logo) | Timezone & currency | Retention |
  Round-robin | Support contact | Help text
```
- Erasure confirmation explains what is removed (lead fields, files, exports) and what is kept (audit events, anonymised counts).
- States: LOADING, EMPTY, ERROR, OFFLINE, DENIED (non-Admin 403 page), CHANGED.

---

## 3. Mobile-only profile

```
Profile
  [Avatar] Name, role, organisation
  Devices & sessions      -> list, [Sign out this device]
  Change password         -> old, new, confirm
  Two-factor authentication  (enrol / recovery codes / status)
  Notifications           -> permission status, [Open settings] if denied
  Help                    -> in-app help (SET-06)
  Privacy notice          -> notice text / link
  Request account deletion -> form -> confirmation (STORE-01)
  App version             -> version + update required screen if blocked (SET-07)
  [ Sign out ]  [ Sign out of all devices ]
```
- Blocked-version screen: "This version is no longer supported. Update to continue." No data shown.
- States: LOADING, ERROR, OFFLINE (cached profile, sign-out still works), DENIED, CHANGED.

---

## 4. State coverage checklist (to reuse in widget/e2e tests)

| Screen | Loading | Empty | Error+retry | Offline | Denied | Changed |
|---|---|---|---|---|---|---|
| Sign in, MFA, forgot, reset, invite | ✓ | n/a | ✓ | ✓ | n/a | n/a |
| Setup checklist | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Home | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Lead list / board | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Add / edit lead | ✓ | n/a | ✓ | ✓ | ✓ | ✓ |
| Lead detail | ✓ | n/a | ✓ | ✓ | ✓ (404) | ✓ |
| Follow-ups, visits | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Properties | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Import wizard | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Users, teams, config | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Reports | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Audit, privacy, settings | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Mobile profile | ✓ | n/a | ✓ | ✓ | n/a | ✓ |

## 5. Speed target (plan 7.3)

Find a lead (search by phone), change stage, schedule a follow-up in under 30 seconds, confirmed with real agents during Phase 5 pilot. Layouts above keep "Change stage" and "Schedule follow-up" one tap from lead detail and one screen from search.
