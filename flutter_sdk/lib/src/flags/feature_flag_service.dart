import '../models/client_config_model.dart';
import '../models/feature_flag_model.dart';
import '../storage/local_storage.dart';

class FeatureFlagService {
  FeatureFlagService(this._storage);

  final DriftLabStorage _storage;

  final Map<String, FeatureFlagModel> _flagsByKey = {};
  final Map<String, bool> _flagOverrides = {};

  Map<String, bool> get flagOverrides => Map.unmodifiable(_flagOverrides);
  Map<String, FeatureFlagModel> get flagsByKey => Map.unmodifiable(_flagsByKey);

  Future<void> loadOverrides() async {
    _flagOverrides
      ..clear()
      ..addAll(_storage.readFlagOverrides());
  }

  void applyConfig(ClientConfigModel config) {
    _flagsByKey
      ..clear()
      ..addEntries(config.flags.map((flag) => MapEntry(flag.key, flag)));
  }

  bool isFeatureEnabled(String key, {bool defaultValue = false}) {
    if (_flagOverrides.containsKey(key)) {
      return _flagOverrides[key] ?? defaultValue;
    }
    return _flagsByKey[key]?.enabled ?? defaultValue;
  }

  Map<String, dynamic>? getFlagPayload(String key) => _flagsByKey[key]?.payloadJson;

  Future<void> setFlagOverride(String key, bool enabled) async {
    _flagOverrides[key] = enabled;
    await _storage.writeFlagOverrides(_flagOverrides);
  }

  Future<void> clearFlagOverride(String key) async {
    _flagOverrides.remove(key);
    await _storage.writeFlagOverrides(_flagOverrides);
  }

  Future<void> clearAllFlagOverrides() async {
    _flagOverrides.clear();
    await _storage.writeFlagOverrides(_flagOverrides);
  }
}
