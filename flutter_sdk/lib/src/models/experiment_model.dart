import 'package:json_annotation/json_annotation.dart';

import 'experiment_variant_model.dart';

part 'experiment_model.g.dart';

@JsonSerializable(explicitToJson: true)
class ExperimentModel {
  const ExperimentModel({
    required this.key,
    required this.status,
    required this.rolloutPercentage,
    required this.primaryMetric,
    required this.variants,
    this.targetingRulesJson,
  });

  final String key;
  final String status;

  @JsonKey(name: 'rollout_percentage')
  final double rolloutPercentage;

  @JsonKey(name: 'primary_metric')
  final String primaryMetric;

  final List<ExperimentVariantModel> variants;

  @JsonKey(name: 'targeting_rules_json')
  final Map<String, dynamic>? targetingRulesJson;

  factory ExperimentModel.fromJson(Map<String, dynamic> json) =>
      _$ExperimentModelFromJson(json);

  Map<String, dynamic> toJson() => _$ExperimentModelToJson(this);
}
