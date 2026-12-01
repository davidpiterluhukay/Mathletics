import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mathletics/model/app_profile.dart';

class ProfileRepository {
  ProfileRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static final Uri _profileUri = Uri.parse(
    'https://mathletics.smaaveros.sch.id/db/get/profile/?id=1',
  );

  Future<AppProfile> getProfile() async {
    final response = await _client
        .get(_profileUri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Server mengembalikan status ${response.statusCode}.');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Format respons API tidak sesuai.');
    }
    if (decoded['success'] != 1) {
      throw Exception(decoded['message'] as String? ?? 'Gagal mengambil profil.');
    }

    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Data profil tidak ditemukan pada respons API.');
    }
    return AppProfile.fromJson(data);
  }

  void dispose() => _client.close();
}


