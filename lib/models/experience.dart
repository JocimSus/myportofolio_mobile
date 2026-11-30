import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String description;
  final String category;
  @JsonKey(name: 'thumbnail', defaultValue: '', toJson: _thumbnailToJson)
  final String thumbnailUrl;
  @JsonKey(toJson: formatDate)
  final DateTime startDate;
  @JsonKey(toJson: _optionalDateToJson)
  final DateTime? endDate;

  const Experience({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    this.thumbnailUrl = '',
    required this.startDate,
    this.endDate,
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);

  static const categories = {
    'internship': 'Internship',
    'research': 'Research',
    'volunteer': 'Volunteer',
    'part-time': 'Part-Time',
    'full-time': 'Full-Time',
    'freelance': 'Freelance',
    'competition': 'Competition',
    'organization': 'Organization',
    'committee': 'Committee',
    'community': 'Community',
  };

  String get categoryLabel => categories[category] ?? category;

  static String? _thumbnailToJson(String url) => url.isEmpty ? null : url;

  static String? _optionalDateToJson(DateTime? date) =>
      date == null ? null : formatDate(date);

  bool get isOngoing => endDate == null;

  static String formatDate(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return "${date.year}-$month-$day";
  }

  String get periodLabel {
    final String start = formatDate(startDate);
    return isOngoing
        ? "$start - Sedang berlangsung"
        : "$start - ${formatDate(endDate!)}";
  }
}
