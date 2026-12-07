import 'package:flutter/foundation.dart';
import 'package:mathletics/model/practice_contextual_question.dart';
import 'package:mathletics/model/student_profile.dart';
import 'package:mathletics/repository/practice_contextual_repository.dart';
import 'package:mathletics/repository/session_repository.dart';
import 'package:mathletics/repository/student_profile_repository.dart';

class PracticeContextualViewModel extends ChangeNotifier {
  PracticeContextualViewModel({
    SessionRepository? sessionRepository,
    StudentProfileRepository? profileRepository,
    PracticeContextualRepository? questionRepository,
  }) : _sessionRepository = sessionRepository ?? SessionRepository(),
       _profileRepository = profileRepository ?? StudentProfileRepository(),
       _questionRepository =
           questionRepository ?? PracticeContextualRepository();

  final SessionRepository _sessionRepository;
  final StudentProfileRepository _profileRepository;
  final PracticeContextualRepository _questionRepository;

  String? studentEmail;
  StudentProfile? studentProfile;
  PracticeContextualQuestion? question;
  String? profileErrorMessage;
  String? questionErrorMessage;
  bool isLoadingProfile = false;
  bool isLoadingQuestion = false;
  bool _disposed = false;

  Future<void> load() async {
    studentEmail = _sessionRepository.getStudentEmail();
    await Future.wait([loadProfile(), loadQuestion()]);
  }

  Future<void> loadProfile() async {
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

  Future<void> loadQuestion() async {
    isLoadingQuestion = true;
    questionErrorMessage = null;
    _notifyIfActive();

    try {
      question = await _questionRepository.getQuestion();
    } catch (_) {
      questionErrorMessage =
          'Soal belum dapat dimuat. Periksa koneksi lalu coba lagi.';
    } finally {
      isLoadingQuestion = false;
      _notifyIfActive();
    }
  }

  bool checkAnswer(String input) {
    final submittedAnswer = num.tryParse(input.trim());
    return submittedAnswer != null &&
        question != null &&
        submittedAnswer == question!.answer;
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
