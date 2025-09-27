import 'package:quizz/models/theme.dart';

class Phase {
  final int id;
  final String name;
  final String description;
  final int pointsPerQuestion;
  final int order;
  final List<THeme> themes;

  Phase({
    required this.id,
    required this.name,
    required this.description,
    required this.pointsPerQuestion,
    required this.order,
    this.themes = const [],
  });

  factory Phase.fromJson(Map<String, dynamic> json) {
    return Phase(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      pointsPerQuestion: json['points_per_question'],
      order: json['order'],
      themes: json['themes'] != null
          ? (json['themes'] as List).map((t) => THeme.fromJson(t)).toList()
          : [],
    );
  }
}