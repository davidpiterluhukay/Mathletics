import 'package:flutter/foundation.dart';
import 'package:mathletics/model/dashboard_menu.dart';
import 'package:mathletics/model/student_profile.dart';
import 'package:mathletics/repository/session_repository.dart';
import 'package:mathletics/repository/student_profile_repository.dart';

class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel({
    SessionRepository? sessionRepository,
    StudentProfileRepository? profileRepository,
  }) : _sessionRepository = sessionRepository ?? SessionRepository(),
       _profileRepository = profileRepository ?? StudentProfileRepository();

  final SessionRepository _sessionRepository;
  final StudentProfileRepository _profileRepository;
  bool _disposed = false;

  String? studentEmail;
  StudentProfile? studentProfile;
  String? profileErrorMessage;
  String? logoutErrorMessage;
  bool isLoadingProfile = false;
  bool isLoggingOut = false;
  final List<DashboardMenu> menuItems = const [
    DashboardMenu(
      title: 'Practice',
      assetPath: 'images/icon_practice.png',
      routeKey: 'practice',
    ),
    DashboardMenu(
      title: 'Assessment',
      assetPath: 'images/icon_assesment.png',
      routeKey: 'assesment',
    ),
    DashboardMenu(
      title: 'History',
      assetPath: 'images/icon_history.png',
      routeKey: 'history',
    ),
    DashboardMenu(
      title: 'Schedule',
      assetPath: 'images/icon_schedule.png',
      routeKey: 'schedule',
    ),
    DashboardMenu(
      title: 'Profile',
      assetPath: 'images/icon_profile.png',
      routeKey: 'profile',
    ),
    DashboardMenu(
      title: 'Top Up',
      assetPath: 'images/icon_topup.png',
      routeKey: 'topup',
    ),
  ];

  String? selectedMenuTitle;

  void selectMenu(DashboardMenu menu) {
    selectedMenuTitle = menu.title;
    notifyListeners();
  }

  Future<void> loadProfile() async {
    isLoadingProfile = true;
    profileErrorMessage = null;
    if (!_disposed) notifyListeners();

    try {
      studentEmail = _sessionRepository.getStudentEmail();
      if (studentEmail == null || studentEmail!.trim().isEmpty) {
        profileErrorMessage =
            'Email sesi tidak ditemukan. Silakan login kembali.';
        return;
      }

      final result = await _profileRepository.getProfile(email: studentEmail!);
      if (result.success && result.profile != null) {
        studentProfile = result.profile;
      } else {
        profileErrorMessage = 'Profil siswa tidak ditemukan.';
      }
    } catch (_) {
      profileErrorMessage =
          'Profil siswa belum dapat dimuat. Periksa koneksi lalu coba lagi.';
    } finally {
      isLoadingProfile = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> logout() async {
    isLoggingOut = true;
    logoutErrorMessage = null;
    if (!_disposed) notifyListeners();

    try {
      await _sessionRepository.clearSession();
      return true;
    } catch (_) {
      logoutErrorMessage = 'Sesi belum dapat dihapus. Silakan coba lagi.';
      return false;
    } finally {
      isLoggingOut = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _profileRepository.dispose();
    super.dispose();
  }
}
