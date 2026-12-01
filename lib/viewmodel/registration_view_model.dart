import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:mathletics/model/school.dart';
import 'package:mathletics/model/student_registration.dart';
import 'package:mathletics/repository/school_repository.dart';
import 'package:mathletics/repository/student_registration_repository.dart';

class RegistrationViewModel extends ChangeNotifier {
  RegistrationViewModel({
    StudentRegistrationRepository? repository,
    SchoolRepository? schoolRepository,
  })  : _repository = repository ?? StudentRegistrationRepository(),
        _schoolRepository = schoolRepository ?? SchoolRepository();

  final StudentRegistrationRepository _repository;
  final SchoolRepository _schoolRepository;
  bool isSubmitting = false;
  bool isLoadingSchools = false;
  String? errorMessage;
  String? schoolLoadError;
  List<School> schools = [];
  bool _disposed = false;

  Future<void> loadSchools() async {
    isLoadingSchools = true;
    schoolLoadError = null;
    if (!_disposed) notifyListeners();

    try {
      schools = await _schoolRepository.getSchools();
      if (schools.isEmpty) schoolLoadError = 'Daftar sekolah masih kosong.';
    } catch (_) {
      schoolLoadError = 'Daftar sekolah tidak dapat dimuat. Coba lagi.';
    } finally {
      isLoadingSchools = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> register(StudentRegistration registration) async {
    isSubmitting = true;
    errorMessage = null;
    if (!_disposed) notifyListeners();

    try {
      final result = await _repository.register(registration);
      if (result.success) return true;

      errorMessage = result.message.toLowerCase() == 'failed' ||
              result.message.trim().isEmpty
          ? 'Registrasi gagal. Periksa kembali data yang Anda masukkan.'
          : result.message;
      return false;
    } on TimeoutException {
      errorMessage =
          'Server terlalu lama merespons. Coba lagi beberapa saat nanti.';
      return false;
    } on HandshakeException {
      errorMessage =
          'Koneksi HTTPS ke server gagal. Periksa konfigurasi sertifikat server.';
      return false;
    } on SocketException {
      errorMessage = 'Tidak dapat terhubung ke server registrasi.';
      return false;
    } on http.ClientException {
      errorMessage =
          'Request HTTP gagal. Periksa alamat endpoint dan koneksi ke server.';
      return false;
    } on RegistrationApiException catch (error) {
      errorMessage = error.message;
      return false;
    } on FormatException {
      errorMessage = 'Respons server tidak dapat dibaca sebagai JSON.';
      return false;
    } catch (error) {
      errorMessage = 'Terjadi kesalahan saat registrasi (${error.runtimeType}).';
      return false;
    } finally {
      isSubmitting = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _repository.dispose();
    _schoolRepository.dispose();
    super.dispose();
  }
}

