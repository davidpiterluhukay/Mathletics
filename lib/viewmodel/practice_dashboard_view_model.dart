import 'package:flutter/foundation.dart';
import 'package:mathletics/model/practice_question_model.dart';
import 'package:mathletics/model/student_profile.dart';
import 'package:mathletics/repository/practice_question_repository.dart';
import 'package:mathletics/repository/session_repository.dart';
import 'package:mathletics/repository/student_profile_repository.dart';

class PracticeDashboardViewModel extends ChangeNotifier {
  PracticeDashboardViewModel({
    SessionRepository? sessionRepository,
    StudentProfileRepository? profileRepository,
    PracticeQuestionRepository? questionRepository,
  }) : _sessionRepository = sessionRepository ?? SessionRepository(),
       _profileRepository = profileRepository ?? StudentProfileRepository(),
       _questionRepository = questionRepository ?? PracticeQuestionRepository();

  final SessionRepository _sessionRepository;
  final StudentProfileRepository _profileRepository;
  final PracticeQuestionRepository _questionRepository;

  String? studentEmail;
  StudentProfile? studentProfile;
  List<PracticeQuestionModel> questionModels = [];

  bool isLoadingProfile = false;
  bool isLoadingQuestions = false;
  String? profileErrorMessage;
  String? questionErrorMessage;
  bool _disposed = false;

  Future<void> loadDashboard() async {
    studentEmail = _sessionRepository.getStudentEmail();
    if (studentEmail == null || studentEmail!.trim().isEmpty) {
      profileErrorMessage =
          'Email sesi tidak ditemukan. Silakan login kembali.';
      _notifyIfActive();
      await loadQuestionModels();
      return;
    }

    await Future.wait([loadStudentProfile(), loadQuestionModels()]);
  }

  Future<void> loadStudentProfile() async {
    final email = studentEmail ?? _sessionRepository.getStudentEmail();
    if (email == null || email.trim().isEmpty) {
      profileErrorMessage =
          'Email sesi tidak ditemukan. Silakan login kembali.';
      _notifyIfActive();
      return;
    }

    studentEmail = email;
    isLoadingProfile = true;
    profileErrorMessage = null;
    _notifyIfActive();

    try {
      final result = await _profileRepository.getProfile(email: email);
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
      _notifyIfActive();
    }
  }

  Future<void> loadQuestionModels() async {
    isLoadingQuestions = true;
    questionErrorMessage = null;
    _notifyIfActive();

    try {
      questionModels = await _questionRepository.getQuestionModels();
    } catch (_) {
      questionErrorMessage =
          'Materi latihan belum dapat dimuat. Periksa koneksi lalu coba lagi.';
    } finally {
      isLoadingQuestions = false;
      _notifyIfActive();
    }
  }

  void _notifyIfActive() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _profileRepository.dispose();
    _questionRepository.dispose();
    super.dispose();
  }
}
