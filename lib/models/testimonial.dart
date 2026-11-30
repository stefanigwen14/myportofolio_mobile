import 'package:json_annotation/json_annotation.dart';

part 'testimonial.g.dart';

/// Portfolio testimonial synchronized with the Django REST Framework API.
@JsonSerializable(fieldRename: FieldRename.snake)
class Testimonial {
  const Testimonial({
    required this.relatedExperience,
    required this.message,
    required this.sender,
    this.testimonialImageUrl = "",
    this.id,
    this.sent,
  });

  factory Testimonial.fromJson(Map<String, dynamic> json) =>
      _$TestimonialFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String message;

  @JsonKey(name: 'related_experience')
  final String relatedExperience;

  @JsonKey(name: 'sent')
  final DateTime? sent;

  @JsonKey(name: 'sender')
  final String sender;

  @JsonKey(name: 'image_url')
  final String testimonialImageUrl;

  Map<String, dynamic> toJson() => _$TestimonialToJson(this);
}
