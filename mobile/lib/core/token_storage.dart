import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the JWT and small preferences in the platform keychain / keystore.
class SecureStore {
  SecureStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _tokenKey = 'access_token';
  static const _localeKey = 'locale';

  Future<String?> readToken() => _storage.read(key: _tokenKey);
  Future<void> writeToken(String token) =>
      _storage.write(key: _tokenKey, value: token);
  Future<void> clearToken() => _storage.delete(key: _tokenKey);

  Future<String?> readLocale() => _storage.read(key: _localeKey);
  Future<void> writeLocale(String code) =>
      _storage.write(key: _localeKey, value: code);
}
