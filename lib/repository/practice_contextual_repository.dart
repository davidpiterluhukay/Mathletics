import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mathletics/model/practice_contextual_question.dart';

class PracticeContextualRepository {
  PracticeContextualRepository({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;
  static final Uri _endpoint = Uri.parse(
    'https://mathletics.smaaveros.sch.id/db/get/practice/question_launc/',
  );

  Future<PracticeContextualQuestion> getQuestion() async {
    final response = await _client
        .get(_endpoint, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Soal belum dapat dimuat dari server.');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Format respons soal tidak sesuai.');
    }

    return PracticeContextualQuestion.fromApiResponse(decoded);
  }

  void dispose() => _client.close();
}
