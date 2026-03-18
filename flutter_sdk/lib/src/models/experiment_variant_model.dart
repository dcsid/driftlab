import 'package:json_annotation/json_annotation.dart';

part 'experiment_variant_model.g.dart';

@JsonSerializable()
class ExperimentVariantModel {
  const ExperimentVariantModel({
    required this.key,
    required this.weight,
    this.configPayloadJson,
  });

  final String key;
  final double weight;

  @JsonKey(name: 'config_payload_json')
  final Map<String, dynamic>? configPayloadJson;

  factory ExperimentVariantModel.fromJson(Map<String, dynamic> json) =>
      _$ExperimentVariantModelFromJson(json);

  Map<String, dynamic> toJson() => _$ExperimentVariantModelToJson(this);
}
