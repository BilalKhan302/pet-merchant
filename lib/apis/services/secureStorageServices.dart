import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  final _storage = const FlutterSecureStorage();

  // Token management
  Future<void> saveToken(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }

  Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: 'auth_token');
  }

  // SDK Keys
  Future<void> saveWeChatAppId(String id) async =>
      await _storage.write(key: 'wechat_app_id', value: id);
  Future<String?> getWeChatAppId() async =>
      await _storage.read(key: 'wechat_app_id');

  Future<void> saveAMapApiKey(String key) async =>
      await _storage.write(key: 'amap_api_key', value: key);
  Future<String?> getAMapApiKey() async =>
      await _storage.read(key: 'amap_api_key');
}
