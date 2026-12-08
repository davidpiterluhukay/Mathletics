import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PracticeAnswerCard extends StatelessWidget {
  const PracticeAnswerCard({
    required this.controller,
    required this.canCheckAnswer,
    required this.isLoadingQuestion,
    required this.onCheckAnswer,
    required this.onChangeQuestion,
    super.key,
  });

  final TextEditingController controller;
  final bool canCheckAnswer;
  final bool isLoadingQuestion;
  final VoidCallback onCheckAnswer;
  final VoidCallback onChangeQuestion;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Jawaban',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('practice-answer-input'),
              controller: controller,
              textAlign: TextAlign.center,
              textAlignVertical: TextAlignVertical.center,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[-0-9.,]')),
              ],
              decoration: const InputDecoration(
                hintText: 'Masukkan jawaban angka',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: canCheckAnswer && !isLoadingQuestion
                  ? onCheckAnswer
                  : null,
              child: const Text('Cek Jawaban'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: isLoadingQuestion ? null : onChangeQuestion,
              icon: const Icon(Icons.refresh),
              label: const Text('Ganti Soal'),
            ),
          ],
        ),
      ),
    );
  }
}
