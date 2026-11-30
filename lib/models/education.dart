import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

@JsonSerializable(createToJson: false)
class Education {
  final String id;
  final String institution;
  final String major;
  final String activities;
  final String achievements;
  final String? institutionLogo;

  @JsonKey(name: 'year_started')
  final DateTime yearStarted;

  @JsonKey(name: 'year_graduated')
  final DateTime? yearGraduated;

  const Education({
    required this.id,
    required this.institution,
    required this.major,
    required this.activities,
    required this.achievements,
    required this.yearStarted,
    this.institutionLogo,
    this.yearGraduated,
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  bool get hasLogo => institutionLogo!.trim().isNotEmpty;

  String get yearText {
    final yearStr = yearGraduated == null
        ? '${yearStarted.year}–Now'
        : '${yearStarted.year}${yearGraduated!.year}';
    return yearStr;
  }
}
