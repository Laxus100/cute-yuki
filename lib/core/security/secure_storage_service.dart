import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

class SecureStorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  /// Store API key securely
  static Future<void> setApiKey(String apiKey) async {
    await _storage.write(key: AppConstants.apiKeyKey, value: apiKey);
  }

  /// Retrieve API key
  static Future<String?> getApiKey() async {
    return await _storage.read(key: AppConstants.apiKeyKey);
  }

  /// Delete API key
  static Future<void> deleteApiKey() async {
    await _storage.delete(key: AppConstants.apiKeyKey);
  }

  /// Check if API key exists
  static Future<bool> hasApiKey() async {
    final key = await getApiKey();
    return key != null && key.isNotEmpty;
  }

  /// Store any secure value
  static Future<void> write(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  /// Read any secure value
  static Future<String?> read(String key) async {
    return await _storage.read(key: key);
  }

  /// Delete a secure value
  static Future<void> deleteKey(String key) async {
    await _storage.delete(key: key);
  }

  /// Clear all secure storage
  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
