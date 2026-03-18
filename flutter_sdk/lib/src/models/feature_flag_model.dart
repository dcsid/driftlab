import 'package:json_annotation/json_annotation.dart';

part 'feature_flag_model.g.dart';

@JsonSerializable()
class FeatureFlagModel {
  const FeatureFlagModel({
    required this.key,
    required this.enabled,
    this.payloadJson,
  });

  final String key;
  final bool enabled;

  @JsonKey(name: 'payload_json')
  final Map<String, dynamic>? payloadJson;

  factory FeatureFlagModel.fromJson(Map<String, dynamic> json) =>
      _$FeatureFlagModelFromJson(json);

  Map<String, dynamic> toJson() => _$FeatureFlagModelToJson(this);
}
