import 'package:dio/dio.dart';

import '../models/client_config_model.dart';
import '../storage/local_storage.dart';

class ConfigRepository {
  ConfigRepository(this._dio, this._storage);

  final Dio _dio;
  final DriftLabStorage _storage;

  Future<ClientConfigModel> fetchRemoteConfig() async {
    final response = await _dio.get<Map<String, dynamic>>('/config');
    final data = response.data;
    if (data == null) {
      throw Exception('Config response was empty');
    }
    return ClientConfigModel.fromJson(data);
  }

  Future<ClientConfigModel?> loadCachedConfig() async {
    final raw = _storage.readCachedConfig();
    if (raw == null) {
      return null;
    }
    try {
      return ClientConfigModel.fromJson(raw);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCachedConfig(ClientConfigModel config) {
    return _storage.writeCachedConfig(config.toJson());
  }
}
