// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driftlab_event_model.dart';

DriftLabEventModel _$DriftLabEventModelFromJson(Map<String, dynamic> json) =>
    DriftLabEventModel(
      userId: json['user_id'] as String,
      eventName: json['event_name'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      properties: json['properties'] as Map<String, dynamic>,
      experimentContext: json['experiment_context'] as Map<String, dynamic>,
      platform: json['platform'] as String?,
      appVersion: json['app_version'] as String?,
    );

Map<String, dynamic> _$DriftLabEventModelToJson(DriftLabEventModel instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'event_name': instance.eventName,
      'timestamp': instance.timestamp.toIso8601String(),
      'properties': instance.properties,
      'experiment_context': instance.experimentContext,
      'platform': instance.platform,
      'app_version': instance.appVersion,
    };
