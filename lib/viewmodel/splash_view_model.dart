import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mathletics/model/app_profile.dart';
import 'package:mathletics/repository/profile_repository.dart';
import 'package:mathletics/repository/session_repository.dart';

class SplashViewModel extends ChangeNotifier {
  SplashViewModel({
    ProfileRepository? profileRepository,
    SessionRepository? sessionRepository,
  })  : _profileRepository = profileRepository ?? ProfileRepository(),
        _sessionRepository = sessionRepository ?? SessionRepository();

  final ProfileRepository _profileRepository;
  final SessionRepository _sessionRepository;
  Timer? _splashTimer;
  bool _disposed = false;

  AppProfile? profile;
  String? errorMessage;
  bool isLoading = false;
  bool hasActiveSession = false;
  bool shouldNavigate = false;

  void startSplash() {
    final email = _sessionRepository.getStudentEmail();
    hasActiveSession = email != null && email.trim().isNotEmpty;
    loadProfile();
    _splashTimer = Timer(const Duration(seconds: 3), () {
      if (_disposed) return;
      shouldNavigate = true;
      notifyListeners();
    });
  }

  Future<void> loadProfile() async {
    isLoading = true;
    errorMessage = null;
    if (!_disposed) notifyListeners();

    try {
      profile = await _profileRepository.getProfile();
    } catch (_) {
      errorMessage =
          'Profil aplikasi belum dapat dimuat. Periksa koneksi internet.';
    } finally {
      isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _splashTimer?.cancel();
    _profileRepository.dispose();
    super.dispose();
  }
}

