import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const String accessTokenKey = 'access_token';
const String refreshTokenKey = 'refresh_token';

const FlutterSecureStorage _storage = FlutterSecureStorage();
const Duration _storageTimeout = Duration(seconds: 2);

Future<void> writeStoredToken(String key, String value) async {
  try {
    await _storage.write(key: key, value: value).timeout(_storageTimeout);
  } catch (_) {
    // Storage can be unavailable in tests; the in-memory flow still works.
  }
}

Future<String?> readStoredToken(String key) async {
  try {
    return await _storage.read(key: key).timeout(_storageTimeout);
  } catch (_) {
    return null;
  }
}
