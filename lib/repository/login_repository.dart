import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mathletics/model/student_account.dart';

class LoginApiException implements Exception {
  const LoginApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class LoginRepository {
  LoginRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static final Uri _loginEndpoint = Uri.parse(
    'https://mathletics.smaaveros.sch.id/db/get/cekAccount/student/',
  );

  Future<LoginResult> login({
    required String email,
    required String password,
  }) async {
    final uri = _loginEndpoint.replace(
      queryParameters: {
        'student_email': email,
        'student_password': password,
      },
    );

    final response = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw LoginApiException(
        'Server mengembalikan status HTTP ${response.statusCode}.',
      );
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const LoginApiException(
        'Respons server bukan JSON yang valid.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const LoginApiException(
        'Format respons login tidak dikenali.',
      );
    }

    return LoginResult.fromJson(decoded);
  }

  void dispose() => _client.close();
}

