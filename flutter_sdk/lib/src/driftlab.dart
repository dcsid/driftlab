import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'analytics/event_tracker.dart';
import 'assignment/deterministic_assignment_service.dart';
import 'config/config_repository.dart';
import 'experiments/experiment_service.dart';
import 'flags/feature_flag_service.dart';
import 'models/client_config_model.dart';
import 'models/driftlab_event_model.dart';
import 'storage/local_storage.dart';

class DriftLab extends ChangeNotifier {
  DriftLab._();

  static final DriftLab instance = DriftLab._();

  final DriftLabStorage _storage = DriftLabStorage();
  final DeterministicAssignmentService _assignmentService =
      DeterministicAssignmentService();

  bool _initialized = false;
  bool _isRefreshing = false;

  late Dio _dio;
  late ConfigRepository _configRepository;
  late ExperimentService _experimentService;
  late FeatureFlagService _flagService;
  late EventTracker _eventTracker;

  ClientConfigModel? _currentConfig;
  String? _userId;
  String? _appVersion;

  bool get isInitialized => _initialized;
  bool get isRefreshing => _isRefreshing;
  String get userId => _userId ?? 'unknown';
  ClientConfigModel? get currentConfig => _currentConfig;
  Map<String, String> get currentAssignments => _experimentService.currentAssignments;
  Map<String, String> get variantOverrides => _experimentService.variantOverrides;
  Map<String, bool> get flagOverrides => _flagService.flagOverrides;
  List<String> get experimentKeys => _experimentService.experimentKeys;
  Map<String, bool> get remoteFlags => _flagService.flagsByKey.map(
        (key, value) => MapEntry(key, value.enabled),
      );
  List<DriftLabEventModel> get recentEvents => _eventTracker.recentEvents;

  Future<void> initialize({
    required String baseUrl,
    String? apiKey,
    String? appVersion,
    Duration timeout = const Duration(seconds: 6),
  }) async {
    if (_initialized) {
      return;
    }

    _appVersion = appVersion;
    await _storage.initialize();
    _userId = await _resolveStableUserId();

    _dio = Dio(
      BaseOptions(
        baseUrl: _normalizeApiBaseUrl(baseUrl),
        connectTimeout: timeout,
        receiveTimeout: timeout,
        headers: {
          if (apiKey != null && apiKey.isNotEmpty) 'x-api-key': apiKey,
        },
      ),
    );

    _configRepository = ConfigRepository(_dio, _storage);
    _experimentService = ExperimentService(_assignmentService, _storage);
    _flagService = FeatureFlagService(_storage);
    _eventTracker = EventTracker(_dio, appVersion: _appVersion);

    await _experimentService.loadOverrides();
    await _flagService.loadOverrides();

    final cachedConfig = await _configRepository.loadCachedConfig();
    if (cachedConfig != null) {
      _applyConfig(cachedConfig, persist: false);
    }

    _initialized = true;
    notifyListeners();

    await refreshConfig();
  }

  Future<void> refreshConfig() async {
    if (!_initialized || _isRefreshing) {
      return;
    }

    _isRefreshing = true;
    notifyListeners();

    try {
      final fresh = await _configRepository.fetchRemoteConfig();
      _applyConfig(fresh);
    } catch (_) {
      // Keep operating with last known good config or defaults.
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  bool isFeatureEnabled(String flagKey, {bool defaultValue = false}) {
    if (!_initialized) {
      return defaultValue;
    }
    return _flagService.isFeatureEnabled(flagKey, defaultValue: defaultValue);
  }

  String? getVariant(String experimentKey) {
    if (!_initialized) {
      return null;
    }
    return _experimentService.getVariant(experimentKey);
  }

  Map<String, dynamic>? getVariantPayload(String experimentKey) {
    if (!_initialized) {
      return null;
    }
    return _experimentService.getAssignedPayload(experimentKey);
  }

  Future<void> trackEvent(
    String name, {
    Map<String, dynamic> properties = const {},
    Map<String, dynamic>? extraContext,
  }) async {
    if (!_initialized) {
      return;
    }

    await _eventTracker.track(
      userId: userId,
      eventName: name,
      properties: properties,
      experimentContext: {
        'assignments': currentAssignments,
        'config_version': _currentConfig?.configVersion,
        if (extraContext != null) ...extraContext,
      },
    );
  }

  Future<void> flushEvents() async {
    if (!_initialized) {
      return;
    }
    await _eventTracker.flush();
  }

  Future<void> setVariantOverride(String experimentKey, String variantKey) async {
    await _experimentService.setVariantOverride(experimentKey, variantKey);
    notifyListeners();
  }

  Future<void> clearVariantOverride(String experimentKey) async {
    await _experimentService.clearVariantOverride(experimentKey);
    _recomputeAssignments();
    notifyListeners();
  }

  Future<void> clearAllVariantOverrides() async {
    await _experimentService.clearAllVariantOverrides();
    _recomputeAssignments();
    notifyListeners();
  }

  Future<void> setFlagOverride(String flagKey, bool enabled) async {
    await _flagService.setFlagOverride(flagKey, enabled);
    notifyListeners();
  }

  Future<void> clearFlagOverride(String flagKey) async {
    await _flagService.clearFlagOverride(flagKey);
    notifyListeners();
  }

  Future<void> clearAllFlagOverrides() async {
    await _flagService.clearAllFlagOverrides();
    notifyListeners();
  }

  List<String> getVariantsForExperiment(String experimentKey) {
    return _experimentService
        .getVariants(experimentKey)
        .map((variant) => variant.key)
        .toList(growable: false);
  }

  Map<String, dynamic> getConfigSnapshot() {
    return _currentConfig?.toJson() ?? <String, dynamic>{};
  }

  String _normalizeApiBaseUrl(String baseUrl) {
    if (baseUrl.endsWith('/api/v1')) {
      return baseUrl;
    }
    return '${baseUrl.replaceAll(RegExp(r"/+$"), "")}/api/v1';
  }

  Future<String> _resolveStableUserId() async {
    final existing = _storage.readUserId();
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }

    const uuid = Uuid();
    final generated = uuid.v4();
    await _storage.writeUserId(generated);
    return generated;
  }

  void _applyConfig(ClientConfigModel config, {bool persist = true}) {
    _currentConfig = config;
    _flagService.applyConfig(config);
    _experimentService.applyConfig(config, userId: userId);

    if (persist) {
      _configRepository.saveCachedConfig(config);
    }

    notifyListeners();
  }

  void _recomputeAssignments() {
    final config = _currentConfig;
    if (config == null) {
      return;
    }
    _experimentService.applyConfig(config, userId: userId);
  }
}
