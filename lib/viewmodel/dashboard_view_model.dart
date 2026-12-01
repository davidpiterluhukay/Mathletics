import 'package:flutter/foundation.dart';
import 'package:mathletics/repository/session_repository.dart';

class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel({SessionRepository? sessionRepository})
      : _sessionRepository = sessionRepository ?? SessionRepository();

  final SessionRepository _sessionRepository;
  String? studentEmail;
  String? errorMessage;
  bool isLoggingOut = false;

  void loadSession() {
    studentEmail = _sessionRepository.getStudentEmail();
    notifyListeners();
  }

  Future<bool> logout() async {
    isLoggingOut = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _sessionRepository.clearSession();
      return true;
    } catch (_) {
      errorMessage = 'Sesi belum dapat dihapus. Silakan coba lagi.';
      return false;
    } finally {
      isLoggingOut = false;
      notifyListeners();
    }
  }
}

