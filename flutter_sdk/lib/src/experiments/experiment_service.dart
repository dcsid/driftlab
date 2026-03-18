import '../assignment/deterministic_assignment_service.dart';
import '../models/client_config_model.dart';
import '../models/experiment_model.dart';
import '../models/experiment_variant_model.dart';
import '../storage/local_storage.dart';

class ExperimentService {
  ExperimentService(this._assignmentService, this._storage);

  final DeterministicAssignmentService _assignmentService;
  final DriftLabStorage _storage;

  final Map<String, String> _currentAssignments = {};
  final Map<String, String> _variantOverrides = {};
  final Map<String, ExperimentModel> _experimentsByKey = {};

  Map<String, String> get currentAssignments => Map.unmodifiable(_currentAssignments);
  Map<String, String> get variantOverrides => Map.unmodifiable(_variantOverrides);
  List<String> get experimentKeys => _experimentsByKey.keys.toList(growable: false);

  Future<void> loadOverrides() async {
    _variantOverrides
      ..clear()
      ..addAll(_storage.readVariantOverrides());
  }

  void applyConfig(ClientConfigModel config, {required String userId}) {
    _experimentsByKey
      ..clear()
      ..addEntries(config.experiments.map((exp) => MapEntry(exp.key, exp)));

    _currentAssignments.clear();

    for (final experiment in config.experiments) {
      final override = _variantOverrides[experiment.key];
      if (override != null) {
        _currentAssignments[experiment.key] = override;
        continue;
      }

      final assignment = _assignmentService.assignVariant(userId, experiment);
      if (assignment != null) {
        _currentAssignments[experiment.key] = assignment;
      }
    }
  }

  String? getVariant(String experimentKey) {
    final override = _variantOverrides[experimentKey];
    if (override != null) {
      return override;
    }
    return _currentAssignments[experimentKey];
  }

  Map<String, dynamic>? getAssignedPayload(String experimentKey) {
    final experiment = _experimentsByKey[experimentKey];
    if (experiment == null) {
      return null;
    }

    final variantKey = getVariant(experimentKey);
    if (variantKey == null) {
      return null;
    }

    for (final variant in experiment.variants) {
      if (variant.key == variantKey) {
        return variant.configPayloadJson;
      }
    }

    return null;
  }

  List<ExperimentVariantModel> getVariants(String experimentKey) {
    return _experimentsByKey[experimentKey]?.variants ?? const [];
  }

  Future<void> setVariantOverride(String experimentKey, String variantKey) async {
    _variantOverrides[experimentKey] = variantKey;
    _currentAssignments[experimentKey] = variantKey;
    await _storage.writeVariantOverrides(_variantOverrides);
  }

  Future<void> clearVariantOverride(String experimentKey) async {
    _variantOverrides.remove(experimentKey);
    await _storage.writeVariantOverrides(_variantOverrides);
  }

  Future<void> clearAllVariantOverrides() async {
    _variantOverrides.clear();
    await _storage.writeVariantOverrides(_variantOverrides);
  }
}
