import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const String accessTokenKey = 'access_token';
const String refreshTokenKey = 'refresh_token';
const String lastEmailKey = 'last_email';
const String lastWorkspaceKey = 'last_workspace';

/// Web and mobile both lock a session after 15 minutes without activity.
/// The server also rejects refresh sessions idle for this long.
const Duration sessionIdleTimeout = Duration(minutes: 15);

/// True when the app was in the background for at least [sessionIdleTimeout].
bool shouldLockForInactivity(DateTime? backgroundedAt, DateTime now) {
  if (backgroundedAt == null) return false;
  return now.difference(backgroundedAt) >= sessionIdleTimeout;
}

const FlutterSecureStorage _storage = FlutterSecureStorage();
const Duration _storageTimeout = Duration(seconds: 2);

/// True while an access token is held in memory. The router listens to this
/// value and shows the sign-in screen when there is no session or after the
/// session expires.
final ValueNotifier<bool> sessionSignedIn = ValueNotifier<bool>(false);

String? _accessToken;
String? _refreshToken;

String? get currentAccessToken => _accessToken;
String? get currentRefreshToken => _refreshToken;

Future<void> _writeStorage(String key, String value) async {
  try {
    await _storage.write(key: key, value: value).timeout(_storageTimeout);
  } catch (_) {
    // Storage can be unavailable in tests; the in-memory session still works.
  }
}

Future<String?> _readStorage(String key) async {
  try {
    return await _storage.read(key: key).timeout(_storageTimeout);
  } catch (_) {
    return null;
  }
}

Future<void> _deleteStorage(String key) async {
  try {
    await _storage.delete(key: key).timeout(_storageTimeout);
  } catch (_) {
    // Nothing to clear when storage is unavailable.
  }
}

Future<void> writeStoredToken(String key, String value) async {
  if (key == accessTokenKey) {
    _accessToken = value;
    sessionSignedIn.value = true;
  } else if (key == refreshTokenKey) {
    _refreshToken = value;
  }
  await _writeStorage(key, value);
}

Future<String?> readStoredToken(String key) async {
  if (key == accessTokenKey && _accessToken != null) return _accessToken;
  if (key == refreshTokenKey && _refreshToken != null) return _refreshToken;
  final value = await _readStorage(key);
  if (key == accessTokenKey && value != null) _accessToken = value;
  if (key == refreshTokenKey && value != null) _refreshToken = value;
  return value;
}

/// Saves a new session after sign-in, MFA verification or a token refresh.
Future<void> startSession({
  required String accessToken,
  String? refreshToken,
}) async {
  await writeStoredToken(accessTokenKey, accessToken);
  if (refreshToken != null && refreshToken.isNotEmpty) {
    await writeStoredToken(refreshTokenKey, refreshToken);
  }
}

/// Loads stored tokens at app start, before the router runs.
Future<void> restoreSession() async {
  final access = await _readStorage(accessTokenKey);
  final refresh = await _readStorage(refreshTokenKey);
  _accessToken = access;
  _refreshToken = refresh;
  sessionSignedIn.value = access != null && access.isNotEmpty;
}

/// Clears the session on sign-out or when the refresh token is no longer valid.
Future<void> clearSession() async {
  _accessToken = null;
  _refreshToken = null;
  sessionSignedIn.value = false;
  await _deleteStorage(accessTokenKey);
  await _deleteStorage(refreshTokenKey);
}

/// Remembers the last email and workspace on this device. The password is never stored.
Future<void> rememberSignIn(String email, {String? workspaceSlug}) async {
  await _writeStorage(lastEmailKey, email.trim());
  if (workspaceSlug != null && workspaceSlug.isNotEmpty) {
    await _writeStorage(lastWorkspaceKey, workspaceSlug.trim());
  }
}

Future<String> readLastEmail() async =>
    (await _readStorage(lastEmailKey)) ?? '';

Future<String> readLastWorkspace() async =>
    (await _readStorage(lastWorkspaceKey)) ?? '';

Future<void> forgetLastWorkspace() async => _deleteStorage(lastWorkspaceKey);
