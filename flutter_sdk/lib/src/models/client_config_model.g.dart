// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_config_model.dart';

ClientConfigModel _$ClientConfigModelFromJson(Map<String, dynamic> json) =>
    ClientConfigModel(
      flags: (json['flags'] as List<dynamic>)
          .map((e) => FeatureFlagModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      experiments: (json['experiments'] as List<dynamic>)
          .map((e) => ExperimentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      configVersion: json['config_version'] as String,
      generatedAt: DateTime.parse(json['generated_at'] as String),
      cacheTtlSeconds: json['cache_ttl_seconds'] as int,
    );

Map<String, dynamic> _$ClientConfigModelToJson(ClientConfigModel instance) =>
    <String, dynamic>{
      'flags': instance.flags.map((e) => e.toJson()).toList(),
      'experiments': instance.experiments.map((e) => e.toJson()).toList(),
      'config_version': instance.configVersion,
      'generated_at': instance.generatedAt.toIso8601String(),
      'cache_ttl_seconds': instance.cacheTtlSeconds,
    };
