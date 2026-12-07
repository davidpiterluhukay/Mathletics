import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mathletics/model/student_profile.dart';

class StudentProfileRepository {
  StudentProfileRepository({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;
  static final Uri _profileEndpoint = Uri.parse(
    'https://mathletics.smaaveros.sch.id/db/get/profileStudent/',
  );

  Future<StudentProfileResult> getProfile({required String email}) async {
    final uri = _profileEndpoint.replace(
      queryParameters: {'student_email': email},
    );

    final response = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Server mengembalikan status HTTP ${response.statusCode}.',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Format respons profil siswa tidak sesuai.');
    }

    return StudentProfileResult.fromJson(decoded);
  }

  void dispose() => _client.close();
}
