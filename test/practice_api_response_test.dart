import 'package:flutter_test/flutter_test.dart';
import 'package:mathletics/model/practice_contextual_question.dart';

void main() {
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
