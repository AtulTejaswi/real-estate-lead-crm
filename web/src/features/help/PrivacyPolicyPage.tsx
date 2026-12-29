import { Link } from 'react-router';

/**
 * Public privacy policy page. The store listing and the Play Data Safety form link here.
 * It describes the real behaviour of the app; update it when features or providers change.
 */
export function PrivacyPolicyPage() {
  return (
    <section className="page privacy-policy-page">
      <h1>Privacy policy</h1>
      <p>Last updated: 29 December 2026</p>
      <p>
        This policy explains how the Real Estate Lead Management CRM app and web dashboard handle
        personal data. Real-estate businesses use this service to manage property enquiries from
        their customers. Each business controls its own lead data. The service stores and processes
        that data only to provide the CRM.
      </p>

      <h2>Data we store</h2>
      <ul>
        <li>
          Staff accounts: name, work email, phone number, role, team and sign-in security data such
          as hashed passwords, two-factor secrets and recovery codes.
        </li>
        <li>
          Lead records entered by the business or imported from its own files: name, phone number,
          email address, location, property requirement, budget, source, notes, call and meeting
          outcomes, consent status and do-not-contact flags.
        </li>
        <li>Property records and files that staff upload, such as documents and photos.</li>
        <li>
          Security and audit logs: user and organisation IDs, actions, time, IP address, device
          details and trace IDs.
        </li>
      </ul>
      <p>
        The app does not collect device location, contacts, SMS or call logs. It does not use
        advertising or third-party analytics SDKs. It does not sell personal data.
      </p>

      <h2>How we use data</h2>
      <p>
        We use data only to run the CRM: show leads and tasks to the right staff, send in-app
        reminders, produce reports, keep an audit trail, protect accounts and support the business.
        We do not use lead data for our own marketing or share it with advertisers.
      </p>

      <h2>Where data is stored and how it is protected</h2>
      <ul>
        <li>
          Data is stored on private servers and private storage volumes. The public internet cannot
          reach the database or file storage directly.
        </li>
        <li>
          All traffic between the app and the server uses HTTPS. Web sign-in cookies are HttpOnly,
          Secure and SameSite=Strict, and web access tokens stay in memory.
        </li>
        <li>
          Passwords are stored as salted Argon2id hashes. Two-factor authentication is required for
          Admins.
        </li>
        <li>
          Uploaded files and exports are encrypted at rest with AES-256-GCM in addition to host disk
          encryption. Files are scanned for viruses and image metadata is removed before storage.
        </li>
        <li>
          Every business sees only its own data. Role checks and PostgreSQL row-level security
          enforce this on the server.
        </li>
        <li>
          Backups are encrypted, and access logs never record signed download link parameters.
        </li>
        <li>
          On the mobile app, sign-in tokens are kept in the device secure storage (Android Keystore
          / iOS Keychain). Lead data is not saved in a local database. Android backup and data
          transfer are disabled, and screenshots and the app-switcher preview are blocked.
        </li>
      </ul>

      <h2>How long we keep data</h2>
      <ul>
        <li>
          Leads are kept for the business&apos;s retention setting (default 36 months after a lead
          is lost or archived), then erased with their files and history.
        </li>
        <li>
          Export files are deleted 7 days after they are made, and download links stop working after
          15 minutes.
        </li>
        <li>
          An import source file is deleted after the import job finishes or fails. Import error
          files and row errors are deleted after 30 days.
        </li>
        <li>
          Deleted attachments are removed from storage. Audit records keep actions without contact
          details and are kept for at least 12 months.
        </li>
      </ul>

      <h2>Sharing</h2>
      <p>
        We share data only with hosting, storage and backup providers that run the service for the
        business, under a contract, or when the law requires it. We do not share data with
        advertisers or data brokers.
      </p>

      <h2>Access, correction and deletion</h2>
      <p>
        A lead or staff member can ask the business that holds their data for access, correction or
        deletion. In the app, open Help and tap &ldquo;Request account deletion&rdquo;. The request
        goes to the business Admin, who erases matching leads, files and history. The public{' '}
        <Link to="/account-deletion">account deletion page</Link> explains the same steps. For other
        requests, use the support contact shown on the Help screen in the app or contact the
        business Admin.
      </p>

      <h2>Children</h2>
      <p>The service is for real-estate business staff and is not directed to children under 18.</p>

      <h2>Changes</h2>
      <p>
        We will update this page and its date when the app or its providers change. Please review it
        from time to time.
      </p>

      <p>
        <Link to="/account-deletion">Delete your account</Link> ·{' '}
        <Link to="/sign-in">Back to sign in</Link>
      </p>
    </section>
  );
}
