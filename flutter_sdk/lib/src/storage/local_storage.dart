import 'package:hive_flutter/hive_flutter.dart';

class DriftLabStorage {
  static const String _boxName = 'driftlab_core';

  static const String _userIdKey = 'user_id';
  static const String _cachedConfigKey = 'cached_config';
  static const String _variantOverridesKey = 'variant_overrides';
  static const String _flagOverridesKey = 'flag_overrides';

  Box<dynamic>? _box;

  Future<void> initialize() async {
    if (_box != null) {
      return;
    }
    await Hive.initFlutter();
    _box = await Hive.openBox<dynamic>(_boxName);
  }

  String? readUserId() => _box?.get(_userIdKey) as String?;

  Future<void> writeUserId(String userId) async {
    await _box?.put(_userIdKey, userId);
  }

  Map<String, dynamic>? readCachedConfig() {
    final raw = _box?.get(_cachedConfigKey);
    if (raw is Map) {
      return raw.cast<String, dynamic>();
    }
    return null;
  }

  Future<void> writeCachedConfig(Map<String, dynamic> payload) async {
    await _box?.put(_cachedConfigKey, payload);
  }

  Map<String, String> readVariantOverrides() {
    final raw = _box?.get(_variantOverridesKey);
    if (raw is Map) {
      return raw.map(
        (key, value) => MapEntry(key.toString(), value.toString()),
      );
    }
    return {};
  }

  Future<void> writeVariantOverrides(Map<String, String> overrides) async {
    await _box?.put(_variantOverridesKey, overrides);
  }

  Map<String, bool> readFlagOverrides() {
    final raw = _box?.get(_flagOverridesKey);
    if (raw is Map) {
      return raw.map(
        (key, value) => MapEntry(key.toString(), value == true),
      );
    }
    return {};
  }

  Future<void> writeFlagOverrides(Map<String, bool> overrides) async {
    await _box?.put(_flagOverridesKey, overrides);
  }
}
