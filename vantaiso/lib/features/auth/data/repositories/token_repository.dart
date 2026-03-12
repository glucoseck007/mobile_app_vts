import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:vantaiso/core/storage/secure_storage.dart';

class TokenRepository {
  TokenRepository(this._storage);
  final SecureStorage _storage;

  Future<String?> getAccessToken() => _storage.readAccessToken();
  Future<String?> getRefreshToken() => _storage.readRefreshToken();

  Future<void> setTokens({required String access, required String refresh}) =>
      _storage.saveTokens(access: access, refresh: refresh);

  Future<void> clear() => _storage.clearTokens();

  Future<bool> isAccessTokenExpired() async {
    final token = await getAccessToken();
    if (token == null) return true;
    return JwtDecoder.isExpired(token);
  }
}

final tokenRepoProvider = Provider<TokenRepository>(
  (ref) => TokenRepository(ref.read(secureStorageProvider)),
);
