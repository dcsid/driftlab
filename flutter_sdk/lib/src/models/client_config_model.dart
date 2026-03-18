import 'package:json_annotation/json_annotation.dart';

import 'experiment_model.dart';
import 'feature_flag_model.dart';

part 'client_config_model.g.dart';

@JsonSerializable(explicitToJson: true)
class ClientConfigModel {
  const ClientConfigModel({
    required this.flags,
    required this.experiments,
    required this.configVersion,
    required this.generatedAt,
    required this.cacheTtlSeconds,
  });

  final List<FeatureFlagModel> flags;
  final List<ExperimentModel> experiments;

  @JsonKey(name: 'config_version')
  final String configVersion;

  @JsonKey(name: 'generated_at')
  final DateTime generatedAt;

  @JsonKey(name: 'cache_ttl_seconds')
  final int cacheTtlSeconds;

  factory ClientConfigModel.fromJson(Map<String, dynamic> json) =>
      _$ClientConfigModelFromJson(json);

  Map<String, dynamic> toJson() => _$ClientConfigModelToJson(this);
}
