class Question {
  final int id;
  final int themeId;
  final String question;
  final List<String> options;
  final int correctAnswer;
  final bool? isAnswered;
  int? selectedAnswer;

  Question({
    required this.id,
    required this.themeId,
    required this.question,
    required this.options,
    required this.correctAnswer,
    this.isAnswered,
    this.selectedAnswer,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'],
      themeId: json['theme_id'],
      question: json['question'],
      options: List<String>.from(json['options']),
      correctAnswer: json['correct_answer'],
      isAnswered: json['is_answered'],
    );
  }
}
