class AnswerSubmission {
  final int questionId;
  final int selectedAnswer;

  AnswerSubmission({
    required this.questionId,
    required this.selectedAnswer,
  });

  Map<String, dynamic> toJson() {
    return {
      'question_id': questionId,
      'selected_answer': selectedAnswer,
    };
  }
}