import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  // iOS: `first_unlock_this_device` mantém o item fora de backups do iCloud
  // e de migração para outro aparelho. Android: Keystore (padrão do v10).
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  static const _keyUToken = 'uToken';
  static const _keyPToken = 'pToken';
  static const _keySessionToken = 'session_token_v1';

  static Future<void> saveCredentials({
    required String userName,
    required String password,
  }) async {
    // Apaga antes de gravar: itens antigos foram salvos com outra
    // acessibilidade no Keychain e um update direto pode falhar no iOS.
    await deleteCredentials();
    await _storage.write(key: _keyUToken, value: userName);
    await _storage.write(key: _keyPToken, value: password);
  }

  static Future<String?> getUserName() async {
    return await _storage.read(key: _keyUToken);
  }

  static Future<String?> getPassword() async {
    return await _storage.read(key: _keyPToken);
  }

  static Future<bool> hasCredentials() async {
    final u = await getUserName();
    final p = await getPassword();
    return (u?.isNotEmpty ?? false) && (p?.isNotEmpty ?? false);
  }

  /// Lança [StateError] se não houver credenciais salvas (antes retornava a
  /// string "null" como usuário/senha e disparava um login inválido).
  static Future<CredentialModel> getCredentials() async {
    final uToken = await getUserName();
    final pToken = await getPassword();

    if (uToken == null || uToken.isEmpty || pToken == null || pToken.isEmpty) {
      throw StateError('Credenciais biométricas ausentes');
    }

    return CredentialModel(uToken: uToken, pToken: pToken);
  }

  static Future<void> deleteCredentials() async {
    await _storage.delete(key: _keyUToken);
    await _storage.delete(key: _keyPToken);
  }

  // ---- Token de sessão (JWT) ----

  static Future<void> saveSessionToken(String value) async {
    await deleteSessionToken();
    await _storage.write(key: _keySessionToken, value: value);
  }

  static Future<String?> getSessionToken() async {
    try {
      return await _storage.read(key: _keySessionToken);
    } catch (_) {
      // Item ilegível (ex.: restaurado de backup em outro aparelho).
      await deleteSessionToken();
      return null;
    }
  }

  static Future<void> deleteSessionToken() async {
    await _storage.delete(key: _keySessionToken);
  }

  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}

class CredentialModel {
  final String uToken;
  final String pToken;

  CredentialModel({required this.uToken, required this.pToken});
}
