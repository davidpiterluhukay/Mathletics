class PracticeContextualQuestion {
  const PracticeContextualQuestion({
    required this.narration,
    required this.answer,
  });

  final String narration;
  final num answer;

  bool matchesAnswer(String userInput) {
    final submittedAnswer = num.tryParse(userInput.trim());
    return submittedAnswer != null && submittedAnswer == answer;
  }

  factory PracticeContextualQuestion.fromApiResponse(
    Map<String, dynamic> json,
  ) {
    final successValue = json['success'];
    final succeeded = successValue == 1 || successValue == '1';
    final data = json['data'];

    if (!succeeded || data is! Map<String, dynamic>) {
      throw FormatException(
        json['message']?.toString() ?? 'Soal kontekstual tidak tersedia.',
      );
    }

    final answerValue = data['jawaban'];
    final answer = answerValue is num
        ? answerValue
        : num.tryParse(answerValue?.toString() ?? '');

    if (answer == null) {
      throw const FormatException('Jawaban soal tidak valid.');
    }

    return PracticeContextualQuestion(
      narration: data['narasi_soal']?.toString() ?? '',
      answer: answer,
    );
  }
}
