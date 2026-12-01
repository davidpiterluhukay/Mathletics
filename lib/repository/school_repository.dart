import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mathletics/model/school.dart';

class SchoolRepository {
  SchoolRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static final Uri _schoolUri = Uri.parse(
    'https://mathletics.smaaveros.sch.id/db/get/school/?',
  );

  Future<List<School>> getSchools() async {
    final response = await _client
        .get(_schoolUri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Server mengembalikan status ${response.statusCode}.');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    dynamic schoolsData = decoded;
    if (decoded is Map<String, dynamic> && decoded.containsKey('data')) {
      schoolsData = decoded['data'];
    }

    if (schoolsData is Map<String, dynamic>) {
      return [School.fromJson(schoolsData)];
    }
    if (schoolsData is List) {
      return schoolsData
          .whereType<Map<String, dynamic>>()
          .map(School.fromJson)
          .toList();
    }

    throw const FormatException('Format respons daftar sekolah tidak sesuai.');
  }

  void dispose() => _client.close();
}

