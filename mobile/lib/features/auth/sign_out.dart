import 'package:crm_mobile/core/api/api_client.dart';
import 'package:crm_mobile/features/auth/auth_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Revokes the refresh token on the server (best effort), then removes all local tokens.
Future<void> signOut(WidgetRef ref) async {
  final refreshToken = await readStoredToken(refreshTokenKey);
  if (refreshToken != null && refreshToken.isNotEmpty) {
    try {
      await ref
          .read(dioProvider)
          .post<dynamic>(
            '/auth/logout',
            data: {'refreshToken': refreshToken},
            options: Options(headers: {'X-Client-Type': 'mobile'}),
          );
    } catch (_) {
      // Offline or already revoked: still clear the tokens on this device below.
    }
  }
  await clearSession();
}
