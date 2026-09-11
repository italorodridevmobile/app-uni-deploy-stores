import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const _keyUToken = 'uToken';
  static const _keyPToken = 'pToken';

  static Future<void> saveCredentials({
    required String userName,
    required String password,
  }) async {
    await _storage.write(key: _keyUToken, value: userName);
    await _storage.write(key: _keyPToken, value: password);
  }

  static Future<String?> getUserName() async {
    return await _storage.read(key: _keyUToken);
  }

  static Future<String?> getPassword() async {
    return await _storage.read(key: _keyPToken);
  }

  static Future<CredentialModel> getCredentials() async {
    final uToken = await getUserName();
    final pToken = await getPassword();

    return CredentialModel(
      uToken: uToken.toString(),
      pToken: pToken.toString(),
    );
  }

  static Future<void> deleteCredentials() async {
    await _storage.delete(key: _keyUToken);
    await _storage.delete(key: _keyPToken);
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
