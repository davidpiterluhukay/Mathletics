import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathletics/view/practice/practice_answer_card.dart';

void main() {
  group('PracticeAnswerCard', () {
    testWidgets('shows the answer input and centers its text', (
      WidgetTester tester,
    ) async {
      // Arrange
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: PracticeAnswerCard(
                controller: controller,
                canCheckAnswer: true,
                isLoadingQuestion: false,
                onCheckAnswer: () {},
                onChangeQuestion: () {},
              ),
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Jawaban'), findsOneWidget);
      expect(find.text('Cek Jawaban'), findsOneWidget);
      expect(find.text('Ganti Soal'), findsOneWidget);
      final input = tester.widget<TextField>(
        find.byKey(const Key('practice-answer-input')),
      );
      expect(input.textAlign, TextAlign.center);
    });

    testWidgets('calls the check callback when its button is tapped', (
      WidgetTester tester,
    ) async {
      // Arrange
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      var checkWasCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: PracticeAnswerCard(
                controller: controller,
                canCheckAnswer: true,
                isLoadingQuestion: false,
                onCheckAnswer: () {
                  checkWasCalled = true;
                },
                onChangeQuestion: () {},
              ),
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Cek Jawaban'));
      await tester.pump();

      // Assert
      expect(checkWasCalled, isTrue);
    });

    testWidgets('calls the change-question callback when tapped', (
      WidgetTester tester,
    ) async {
      // Arrange
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      var changeQuestionWasCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: PracticeAnswerCard(
                controller: controller,
                canCheckAnswer: true,
                isLoadingQuestion: false,
                onCheckAnswer: () {},
                onChangeQuestion: () {
                  changeQuestionWasCalled = true;
                },
              ),
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Ganti Soal'));
      await tester.pump();

      // Assert
      expect(changeQuestionWasCalled, isTrue);
    });

    testWidgets('disables answer checking while no question is loaded', (
      WidgetTester tester,
    ) async {
      // Arrange
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: PracticeAnswerCard(
                controller: controller,
                canCheckAnswer: false,
                isLoadingQuestion: true,
                onCheckAnswer: () {},
                onChangeQuestion: () {},
              ),
            ),
          ),
        ),
      );

      // Act
      final button = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Cek Jawaban'),
      );

      // Assert
      expect(button.onPressed, isNull);
    });
  });
}
