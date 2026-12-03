import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Stores Supabase sessions and PKCE verifiers in Android Keystore/iOS Keychain.
/// Existing session data is migrated from Supabase's default SharedPreferences
/// key once, then removed from the unencrypted store.
class SecureSupabaseStorage extends LocalStorage implements GotrueAsyncStorage {
  SecureSupabaseStorage({
    required this._secureStorage,
    required this._preferences,
    required this._sessionKey,
  });

  final FlutterSecureStorage _secureStorage;
  final SharedPreferences _preferences;
  final String _sessionKey;
  static const _pkcePrefix = 'kscos.supabase.pkce.';

  @override
  Future<void> initialize() async {
    final secureSession = await _secureStorage.read(key: _sessionKey);
    if (secureSession == null) {
      final legacySession = _preferences.getString(_sessionKey);
      if (legacySession != null) {
        await _secureStorage.write(key: _sessionKey, value: legacySession);
        await _preferences.remove(_sessionKey);
      }
    } else {
      // Also remove any stale plaintext copy left by an interrupted migration.
      await _preferences.remove(_sessionKey);
    }
  }

  @override
  Future<bool> hasAccessToken() async =>
      await _secureStorage.read(key: _sessionKey) != null;

  @override
  Future<String?> accessToken() => _secureStorage.read(key: _sessionKey);

  @override
  Future<void> removePersistedSession() =>
      _secureStorage.delete(key: _sessionKey);

  @override
  Future<void> persistSession(String persistSessionString) =>
      _secureStorage.write(key: _sessionKey, value: persistSessionString);

  @override
  Future<String?> getItem({required String key}) =>
      _secureStorage.read(key: '$_pkcePrefix$key');

  @override
  Future<void> removeItem({required String key}) =>
      _secureStorage.delete(key: '$_pkcePrefix$key');

  @override
  Future<void> setItem({required String key, required String value}) =>
      _secureStorage.write(key: '$_pkcePrefix$key', value: value);
}
