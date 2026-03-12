import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vantaiso/core/session/session.dart';
import 'package:vantaiso/core/storage/secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

/// Controls the session state (login/logout/refresh) + persistence.
class SessionController extends StateNotifier<Session?> {
  SessionController(this._storage) : super(null);

  final SecureStorage _storage;

  /// Restore session from secure storage before UI mounts.
  Future<void> hydrate() async {
    final access = await _storage.readAccessToken();
    final refresh = await _storage.readRefreshToken();

    if (access != null && refresh != null) {
      state = Session(
        accessToken: access,
        refreshToken: refresh,
        user: null, // not persisted here, can fetch later if needed
      );
    }
  }

  /// Set a new session (login) and persist it.
  Future<void> setSession(Session session) async {
    state = session;
    await _storage.saveTokens(
      access: session.accessToken,
      refresh: session.refreshToken,
    );
  }

  /// Clear session (logout).
  Future<void> clearSession() async {
    state = null;
    await _storage.clearTokens();
  }

  /// Update access token only (e.g., after refresh).
  Future<void> updateAccessToken(String newAccessToken) async {
    final current = state;
    if (current == null) return;

    final updated = Session(
      accessToken: newAccessToken,
      refreshToken: current.refreshToken,
      user: current.user,
    );

    state = updated;
    await _storage.saveTokens(
      access: updated.accessToken,
      refresh: updated.refreshToken,
    );
  }

  bool get isLoggedIn => state != null;

  /// Get the current session (null if not logged in)
  Session? get currentSession => state;

  /// Check if the current session token is expired
  bool get isTokenExpired {
    final session = state;
    if (session == null) return true;

    try {
      return JwtDecoder.isExpired(session.accessToken);
    } catch (e) {
      // If we can't decode the token, consider it expired
      return true;
    }
  }
}
