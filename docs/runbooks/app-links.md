# Invitation links: Android App Links and iOS Universal Links

An invitation link has this shape:

```
https://<WEB_HOST>/accept-invitation?token=<token>
```

The API creates the link from `WEB_BASE_URL` (`crm.auth.web-base-url`, default
`http://localhost:5173`). Set `WEB_BASE_URL` to the public HTTPS web origin, for example
`https://crm.example.com`. The same host must serve the web app, the two domain files below
and the API (through the same reverse proxy).

How the link resolves:

| Situation | What happens |
|-----------|--------------|
| App installed, link verification passed | The app opens `/accept-invitation?token=...` directly. |
| App installed, link opens in the browser | The page has an **Open in app** link (`realestatecrm://app/accept-invitation?token=...`) and the web form. |
| App not installed | The web page opens. The user sets a password, lands on Home in the browser, and can sign in on the phone later with that email and password. |

The custom scheme `realestatecrm://` is only a fallback for the **Open in app** link. It is
registered on Android and iOS. A verified App Link / Universal Link always uses `https://`.

## 1. Files to host on the web domain

Both files must be served over HTTPS at the domain root, with no redirect, no login and
`Content-Type: application/json`.

### `https://<WEB_HOST>/.well-known/assetlinks.json` (Android)

Copy `infra/app-links/assetlinks.json.example` and replace the fingerprints.

- `package_name`: `com.realestateleadcrm.app` (change only if the application ID changed before the
  first Play upload).
- `sha256_cert_fingerprints`: one entry for each signing key that can install the app:
  - the upload key (`mobile/android/app/upload-keystore.jks`), and
  - the Play App Signing key (Play Console > Setup > App signing > App signing key certificate).

Get the upload key fingerprint on the build machine:

```bash
keytool -list -v -keystore mobile/android/app/upload-keystore.jks -alias upload | grep SHA256
```

Format: 32 colon-separated pairs of uppercase hex characters, for example
`AB:CD:...:12`. The file is a JSON array. A missing or wrong fingerprint makes Android open the
link in the browser instead of the app.

Check after hosting:

```bash
curl -i https://<WEB_HOST>/.well-known/assetlinks.json
# Optional: Google Digital Asset Links check
# https://digitalassetlinks.googleapis.com/v1/statements:list?source.web.site=https://<WEB_HOST>&relation=delegate_permission/common.handle_all_urls
```

### `https://<WEB_HOST>/.well-known/apple-app-site-association` (iOS)

Copy `infra/app-links/apple-app-site-association.example` and replace `REPLACE_WITH_TEAM_ID`
with the Apple Developer Team ID (10 characters, Apple Developer > Membership details).

- The file name has **no extension**.
- Serve it with `Content-Type: application/json`.
- `appIDs`: `<TEAM_ID>.<iOS bundle identifier>`. The Xcode project currently uses
  `com.example.crmMobile`; set the real bundle identifier before the first iOS build and use the
  same value here. `com.realestateleadcrm.app` is the Android application ID.
- `components` limits the link to `/accept-invitation` with a `token` query parameter. Other
  paths stay in the browser.

Check after hosting:

```bash
curl -i https://<WEB_HOST>/.well-known/apple-app-site-association
```

### Nginx

The web containers serve `web/dist` from `/usr/share/nginx/html`. Mount or copy both files into
`/usr/share/nginx/html/.well-known/`. The web configs already include:

```nginx
location ^~ /.well-known/ {
    default_type application/json;
    try_files $uri =404;
}
```

This block stops the single-page-app fallback (`/index.html`) from answering for a missing
domain file, and sends `application/json` for the extension-less Apple file. No `add_header`
is used here, so the server-level security headers still apply.

With Compose, mount the files read-only, for example:

```yaml
volumes:
  - ../app-links/assetlinks.json:/usr/share/nginx/html/.well-known/assetlinks.json:ro
  - ../app-links/apple-app-site-association:/usr/share/nginx/html/.well-known/apple-app-site-association:ro
```

Keep the real files outside the git repository (they are deployment data). An example
reload after the files are in place:

```bash
curl -sSI https://<WEB_HOST>/.well-known/assetlinks.json | grep -i content-type
curl -sSI https://<WEB_HOST>/.well-known/apple-app-site-association | grep -i content-type
```

## 2. Android app configuration

`mobile/android/app/src/main/AndroidManifest.xml` declares:

- an `https` intent filter for host `${appLinkHost}` and path prefix `/accept-invitation`, with
  `android:autoVerify="true"` (Android App Links), and
- a `realestatecrm://app/accept-invitation` intent filter (fallback used by **Open in app**).

`mobile/android/app/build.gradle.kts` reads the host from a Gradle property or environment
variable, with the placeholder default `crm.example.com`:

```bash
cd mobile
flutter build appbundle \
  -PappLinkHost=crm.example.com \
  --dart-define=API_BASE_URL=https://crm.example.com/api/v1
# or: APP_LINK_HOST=crm.example.com flutter build apk ...
```

Pass `-PappLinkHost=<host>` (no scheme, no path) for every release build. The host must match
the one in `assetlinks.json`. Rebuild after a host change; the value is compiled into the
manifest.

Verify on a device or emulator with the release build installed:

```bash
adb shell pm get-app-links com.realestateleadcrm.app
# Expect: https://crm.example.com: verified
adb shell am start -a android.intent.action.VIEW \
  -d "https://crm.example.com/accept-invitation?token=test" com.realestateleadcrm.app
```

On Android 12 and later, verification needs a network connection the first time. If the app
was already installed before the domain files went live, run
`adb shell pm verify-app-links --re-verify com.realestateleadcrm.app` or reinstall the app.

## 3. iOS app configuration

`mobile/ios/Runner/Runner.entitlements` adds the Associated Domains capability:

```xml
<key>com.apple.developer.associated-domains</key>
<array>
    <string>applinks:crm.example.com</string>
</array>
```

- Replace `crm.example.com` with the real host before an iOS build (or set it in Xcode >
  Runner > Signing & Capabilities > Associated Domains).
- `Runner.entitlements` is referenced by `CODE_SIGN_ENTITLEMENTS` in the Runner Debug, Profile
  and Release build settings.
- `Info.plist` registers the `realestatecrm` URL scheme for the **Open in app** fallback.
- The Apple Developer App ID needs the Associated Domains capability enabled. iOS fetches the
  Apple file through Apple's CDN, so changes can take some time to apply.

Verify on a device (not the simulator): open a real invitation link from Notes or Messages.
It must open the app, not Safari. On a Mac, `swcutil show` or Console logs show the
association result. Universal Links need a real domain and an Apple-signed build; neither is
available on the Windows development machine, so this step is not verified yet.

## 4. Local checks that do not need a domain

```bash
# Web: the page offers both the app link and the web password form
cd web && npx vitest run src/features/auth/AcceptInvitationPage.test.tsx

# Mobile: invitation route and token handling
cd mobile && flutter test
```

What remains an owner step:

1. Pick the real web host and set `WEB_BASE_URL` (staging/production).
2. Host `assetlinks.json` (upload key + Play App Signing fingerprints) and
   `apple-app-site-association` (Team ID + iOS bundle ID).
3. Build Android with `-PappLinkHost=<host>`; build iOS on macOS with the real host in
   `Runner.entitlements` and the real bundle identifier.
4. Test both links on real devices with a live invitation token.
