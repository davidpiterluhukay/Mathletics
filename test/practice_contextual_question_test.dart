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

  group('PracticeContextualQuestion.fromApiResponse', () {
    test('parses a successful question response', () {
      // Arrange
      final response = {
        'success': 1,
        'message': 'Success',
        'data': {
          'narasi_soal': 'Darius membeli 2 permen dengan harga 11.',
          'jawaban': 11,
        },
      };

      // Act
      final parsedQuestion = PracticeContextualQuestion.fromApiResponse(
        response,
      );

      // Assert
      expect(parsedQuestion.narration, contains('Darius'));
      expect(parsedQuestion.answer, 11);
    });

    test('throws FormatException when the API response is unsuccessful', () {
      // Arrange
      final response = {
        'success': 0,
        'message': 'Failed',
        'data': <String, dynamic>{},
      };

      // Act
      void parseResponse() {
        PracticeContextualQuestion.fromApiResponse(response);
      }

      // Assert
      expect(parseResponse, throwsFormatException);
    });
  });
}
