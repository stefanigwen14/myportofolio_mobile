import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

@JsonSerializable(createToJson: false)
class Experience {
  final String id;
  final String title;
  final String description;
  final String category;
  final String? thumbnail;

  @JsonKey(name: 'started_at')
  final DateTime startedAt;

  @JsonKey(name: 'ended_at')
  final DateTime? endedAt;

  const Experience({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.startedAt,
    this.thumbnail,
    this.endedAt,
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
    _$ExperienceFromJson(json);

  bool get isOngoing => endedAt == null;

  String get statusText {
    final statusStr = endedAt == null
        ? 'ONGOING'
        : 'FINISHED';
    return statusStr;
  }
  
}