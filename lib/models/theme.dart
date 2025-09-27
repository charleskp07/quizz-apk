import 'package:quizz/models/question.dart';

class THeme {
  final int id;
  final int phaseId;
  final String name;
  final String? description;
  final List<Question> questions;
  final int? totalQuestions;
  final int? answeredQuestions;
  final bool? isCompleted;

  THeme({
    required this.id,
    required this.phaseId,
    required this.name,
    this.description,
    this.questions = const [],
    this.totalQuestions,
    this.answeredQuestions,
    this.isCompleted,
  });

  factory THeme.fromJson(Map<String, dynamic> json) {
    return THeme(
      id: json['id'],
      phaseId: json['phase_id'],
      name: json['name'],
      description: json['description'],
      questions: json['questions'] != null
          ? (json['questions'] as List).map((q) => Question.fromJson(q)).toList()
          : [],
      totalQuestions: json['total_questions'],
      answeredQuestions: json['answered_questions'],
      isCompleted: json['is_completed'],
    );
  }
}