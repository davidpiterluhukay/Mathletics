import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mathletics/model/student_registration.dart';

class RegistrationApiException implements Exception {
  const RegistrationApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class StudentRegistrationRepository {
  StudentRegistrationRepository({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;
  static final Uri _registrationUri = Uri.parse(
    'https://mathletics.smaaveros.sch.id/db/post/registration/student/',
  );

  Future<RegistrationResult> register(StudentRegistration registration) async {
    final response = await _client
        .post(
          _registrationUri,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode(registration.toJson()),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw RegistrationApiException(
        'Server menolak registrasi (HTTP ${response.statusCode}).',
      );
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const RegistrationApiException(
        'Server merespons, tetapi format balasannya bukan JSON yang valid.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const RegistrationApiException(
        'Server mengirim respons dengan format yang tidak dikenali.',
      );
    }

    return RegistrationResult.fromJson(decoded);
  }

  void dispose() => _client.close();
}

