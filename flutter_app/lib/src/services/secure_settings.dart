import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureSettings {
  SecureSettings({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _apiKeyName = 'openai_api_key';
  static const _modelName = 'openai_model';
  static const defaultModel = 'gpt-5.6-sol';

  final FlutterSecureStorage _storage;

  Future<String?> readApiKey() => _storage.read(key: _apiKeyName);

  Future<void> saveApiKey(String value) async {
    final key = value.trim();
    if (key.isEmpty) {
      await _storage.delete(key: _apiKeyName);
    } else {
      await _storage.write(key: _apiKeyName, value: key);
    }
  }

  Future<String> readModel() async =>
      await _storage.read(key: _modelName) ?? defaultModel;

  Future<void> saveModel(String value) =>
      _storage.write(key: _modelName, value: value.trim());
}
