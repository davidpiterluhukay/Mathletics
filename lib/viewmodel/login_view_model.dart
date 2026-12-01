import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:mathletics/model/student_account.dart';
import 'package:mathletics/repository/login_repository.dart';
import 'package:mathletics/repository/session_repository.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({
    LoginRepository? repository,
    SessionRepository? sessionRepository,
  })  : _repository = repository ?? LoginRepository(),
        _sessionRepository = sessionRepository ?? SessionRepository();

  final LoginRepository _repository;
  final SessionRepository _sessionRepository;
  bool isSubmitting = false;
  String? errorMessage;
  bool _disposed = false;

  Future<StudentAccount?> login({
    required String email,
    required String password,
  }) async {
    isSubmitting = true;
    errorMessage = null;
    if (!_disposed) notifyListeners();

    try {
      final result = await _repository.login(
        email: email,
        password: password,
      );

      if (result.success && result.account != null) {
        await _sessionRepository.saveStudentEmail(result.account!.email);
        return result.account;
      }

      errorMessage = 'Akun Belum Terdaftar';
      return null;
    } on TimeoutException {
      errorMessage = 'Server terlalu lama merespons. Coba lagi.';
      return null;
    } on HandshakeException {
      errorMessage = 'Koneksi HTTPS ke server gagal.';
      return null;
    } on SocketException {
      errorMessage = 'Tidak dapat terhubung ke server login.';
      return null;
    } on http.ClientException {
      errorMessage = 'Request login gagal dikirim ke server.';
      return null;
    } on LoginApiException catch (error) {
      errorMessage = error.message;
      return null;
    } catch (_) {
      errorMessage = 'Terjadi kesalahan saat memproses login.';
      return null;
    } finally {
      isSubmitting = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _repository.dispose();
    super.dispose();
  }
}

