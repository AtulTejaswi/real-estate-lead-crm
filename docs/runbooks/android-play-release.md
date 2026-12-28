# Runbook: Android release to Google Play

Status: local build steps done on 28 Dec 2026 (signed App Bundle built, icons and store graphics
ready). Upload, store account setup, device tests and store review need the owner.

## 1. What is ready in the repo

- Application ID `com.realestateleadcrm.app`, label `Real Estate CRM`, version `1.0.0+1`
  (change D2 name or ID before the first upload; the ID cannot change after upload).
- Release signing from `mobile/android/key.properties`; keystore is ignored by git.
- Manifest: `INTERNET` permission, `allowBackup="false"`, `usesCleartextTraffic="false"`,
  network security config that blocks HTTP.
- Launcher icons (legacy, adaptive, monochrome) and Play graphics in
  `docs/phase-12/store-assets/`.
- Sign-in gate, token refresh with rotation, sign out and local token clear.
- Build script: `mobile/tool/build_android_release.sh`.

## 2. Build the signed bundle

On a machine with Flutter 3.50.4, JDK 25 and the Android SDK (see `mobile/README.md`):

```bash
cd mobile
bash tool/build_android_release.sh https://<api-host>/api/v1
```

The URL must be the real HTTPS API base URL (staging or production). The script also builds a
release APK for device testing and writes obfuscation symbols to `build/symbols/`.
On Windows, `mobile/android/gradle.properties` sets `kotlin.incremental=false`; without it the
file_picker plugin build can fail with a Kotlin incremental-cache lock error. The build also
installs Android SDK Platform 35 and CMake 3.22.1 automatically when the licenses are accepted.

Check the output before upload:

```bash
ls -l build/app/outputs/bundle/release/app-release.aab
# Show the signing certificate (CN should be your upload key, not Android Debug).
keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab | head -20
```

## 3. Back up the upload key

`mobile/android/app/upload-keystore.jks` and `mobile/android/key.properties` are ignored by
git. Copy both to a safe offline place (encrypted drive or password manager attachment). The
same upload key must sign every future update. If the key is lost, ask Google Play support to
reset the upload key.

## 4. Google Play Console (owner action)

1. Create the app in Play Console with the name `Real Estate CRM` (or the final D2 name),
   default language English, app type App, category Business.
2. Enrol in **Play App Signing** (recommended, default for new apps). Google keeps the app
   signing key; the local upload key signs uploads.
3. Upload `app-release.aab` to **Internal testing** first. Add yourself and a few testers.
4. Complete the store listing:
   - Short description and full description: `docs/phase-12/STORE_LISTING_AND_PRIVACY_ANSWERS.md`
   - App icon: `docs/phase-12/store-assets/play-icon-512.png` (512x512)
   - Feature graphic: `docs/phase-12/store-assets/play-feature-graphic-1024x500.png`
   - Phone screenshots: at least 2. Capture on a real device with fictional data. Do not show
     real customer names, phone numbers, emails or files.
   - Privacy policy URL: needs the public domain and lawyer-reviewed policy. A hosted URL is
     required before production.
5. Complete **Data Safety** from the answers table in
   `docs/phase-12/STORE_LISTING_AND_PRIVACY_ANSWERS.md`. The app collects lead contact details,
   staff account data, notes and uploaded files; data is encrypted in transit; account deletion
   is requested in Help; no third-party analytics or tracking SDK.
6. Complete **Content rating** (Business/utility category, no ads, no in-app purchases) and
   target audience (18+ / business users, not children).
7. Add the reviewer demo account to the testing notes: a fictional organisation with Agent and
   Admin sign-in details and the MFA recovery code
   (steps in `docs/phase-12/STORE_LISTING_AND_PRIVACY_ANSWERS.md` section 4). The backend must
   be reachable from the internet over HTTPS for review.
8. Run a closed test, fix issues, then promote to production.

## 5. Version bumps for later releases

1. Increase `version:` in `mobile/pubspec.yaml` (for example `1.0.1+2`). Play requires a
   higher version code (`+2`) for every upload.
2. Update `appVersion` in `mobile/lib/features/help/help_screen.dart` to match.
3. Rebuild with the build script, keep the new `build/symbols/` for crash reports, upload the
   new `.aab`.

## 6. Still needed before production

- A deployed HTTPS backend (staging or production) and that URL baked into the bundle.
- Real-device checks: install both APK and Play internal-testing build, sign in, MFA, file
  upload and download, sign out and confirm tokens are cleared, app-switcher privacy screen,
  TalkBack, small/large screens, Android 12+ splash.
- Phone screenshots with fictional data.
- Public privacy policy URL and `/account-deletion` URL on the production domain.
- Lawyer review of the privacy policy, terms and data processing agreement.
- Google Play developer account (company verification, D3) and final D2 name/ID decision.
