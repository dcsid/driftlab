import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../models/experiment_model.dart';

class DeterministicAssignmentService {
  static const int _bucketSize = 10000;

  int _bucket(String seed) {
    final digest = sha256.convert(utf8.encode(seed)).toString();
    return int.parse(digest.substring(0, 12), radix: 16) % _bucketSize;
  }

  bool _inRollout(String userId, ExperimentModel experiment) {
    final bucket = _bucket('$userId:${experiment.key}:rollout');
    final threshold = (experiment.rolloutPercentage.clamp(0, 100) * 100).round();
    return bucket < threshold;
  }

  String? assignVariant(String userId, ExperimentModel experiment) {
    if (experiment.variants.isEmpty) {
      return null;
    }

    if (!_inRollout(userId, experiment)) {
      return null;
    }

    final normalizedWeights = experiment.variants
        .map((variant) => variant.weight <= 0 ? 0.0 : variant.weight)
        .toList();

    final totalWeight = normalizedWeights.fold<double>(
      0.0,
      (sum, weight) => sum + weight,
    );

    if (totalWeight <= 0) {
      return experiment.variants.first.key;
    }

    final bucket = _bucket('$userId:${experiment.key}:variant') / _bucketSize;
    final target = bucket * totalWeight;

    double cumulative = 0;
    for (var i = 0; i < experiment.variants.length; i++) {
      cumulative += normalizedWeights[i];
      if (target <= cumulative) {
        return experiment.variants[i].key;
      }
    }

    return experiment.variants.last.key;
  }
}
