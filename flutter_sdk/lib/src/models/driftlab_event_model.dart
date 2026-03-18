import 'package:json_annotation/json_annotation.dart';

part 'driftlab_event_model.g.dart';

@JsonSerializable()
class DriftLabEventModel {
  const DriftLabEventModel({
    required this.userId,
    required this.eventName,
    required this.timestamp,
    required this.properties,
    required this.experimentContext,
    this.platform,
    this.appVersion,
  });

  @JsonKey(name: 'user_id')
  final String userId;

  @JsonKey(name: 'event_name')
  final String eventName;

  final DateTime timestamp;
  final Map<String, dynamic> properties;

  @JsonKey(name: 'experiment_context')
  final Map<String, dynamic> experimentContext;

  final String? platform;

  @JsonKey(name: 'app_version')
  final String? appVersion;

  factory DriftLabEventModel.fromJson(Map<String, dynamic> json) =>
      _$DriftLabEventModelFromJson(json);

  Map<String, dynamic> toJson() => _$DriftLabEventModelToJson(this);
}
