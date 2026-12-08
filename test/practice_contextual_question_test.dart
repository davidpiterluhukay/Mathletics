import 'package:flutter_test/flutter_test.dart';
import 'package:mathletics/model/practice_contextual_question.dart';

void main() {
  const question = PracticeContextualQuestion(
    narration: 'Contoh soal kontekstual',
    answer: 11,
  );

  group('PracticeContextualQuestion.matchesAnswer', () {
    test('returns true when the submitted answer is correct', () {
      // Arrange
      const input = '11';

      // Act
      final result = question.matchesAnswer(input);

      // Assert
      expect(result, isTrue);
    });

    test('trims whitespace before checking the answer', () {
      // Arrange
      const input = ' 11 ';

      // Act
      final result = question.matchesAnswer(input);

      // Assert
      expect(result, isTrue);
    });

    test('returns false when the submitted answer is incorrect', () {
      // Arrange
      const input = '10';

      // Act
      final result = question.matchesAnswer(input);

      // Assert
      expect(result, isFalse);
    });

    test('returns false when the input is empty', () {
      // Arrange
      const input = '';

      // Act
      final result = question.matchesAnswer(input);

      // Assert
      expect(result, isFalse);
    });

    test('returns false when the input is not a number', () {
      // Arrange
      const input = 'sebelas';

      // Act
      final result = question.matchesAnswer(input);

      // Assert
      expect(result, isFalse);
    });
  });
}
