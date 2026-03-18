// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feature_flag_model.dart';

FeatureFlagModel _$FeatureFlagModelFromJson(Map<String, dynamic> json) =>
    FeatureFlagModel(
      key: json['key'] as String,
      enabled: json['enabled'] as bool,
      payloadJson: json['payload_json'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$FeatureFlagModelToJson(FeatureFlagModel instance) =>
    <String, dynamic>{
      'key': instance.key,
      'enabled': instance.enabled,
      'payload_json': instance.payloadJson,
    };
