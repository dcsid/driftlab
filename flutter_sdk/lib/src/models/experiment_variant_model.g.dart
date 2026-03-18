// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'experiment_variant_model.dart';

ExperimentVariantModel _$ExperimentVariantModelFromJson(
  Map<String, dynamic> json,
) => ExperimentVariantModel(
  key: json['key'] as String,
  weight: (json['weight'] as num).toDouble(),
  configPayloadJson: json['config_payload_json'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$ExperimentVariantModelToJson(
  ExperimentVariantModel instance,
) => <String, dynamic>{
  'key': instance.key,
  'weight': instance.weight,
  'config_payload_json': instance.configPayloadJson,
};
