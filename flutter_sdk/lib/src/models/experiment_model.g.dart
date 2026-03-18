// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'experiment_model.dart';

ExperimentModel _$ExperimentModelFromJson(Map<String, dynamic> json) =>
    ExperimentModel(
      key: json['key'] as String,
      status: json['status'] as String,
      rolloutPercentage: (json['rollout_percentage'] as num).toDouble(),
      primaryMetric: json['primary_metric'] as String,
      variants: (json['variants'] as List<dynamic>)
          .map((e) => ExperimentVariantModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      targetingRulesJson: json['targeting_rules_json'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$ExperimentModelToJson(ExperimentModel instance) =>
    <String, dynamic>{
      'key': instance.key,
      'status': instance.status,
      'rollout_percentage': instance.rolloutPercentage,
      'primary_metric': instance.primaryMetric,
      'variants': instance.variants.map((e) => e.toJson()).toList(),
      'targeting_rules_json': instance.targetingRulesJson,
    };
