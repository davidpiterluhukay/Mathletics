import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mathletics/model/practice_question_model.dart';

class PracticeQuestionRepository {
  PracticeQuestionRepository({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;
  static final Uri _endpoint = Uri.parse(
    'https://mathletics.smaaveros.sch.id/db/get/practice/question_model/',
  );

  Future<List<PracticeQuestionModel>> getQuestionModels() async {
    final response = await _client
        .get(_endpoint, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Server mengembalikan respons HTTP yang tidak berhasil.');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) {
      throw const FormatException('Format daftar materi latihan tidak sesuai.');
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(PracticeQuestionModel.fromJson)
        .toList(growable: false);
  }

  void dispose() => _client.close();
}
