import 'package:get_storage/get_storage.dart';

class SessionRepository {
  SessionRepository({GetStorage? storage}) : _storage = storage ?? GetStorage();

  static const String studentEmailKey = 'student_email';
  final GetStorage _storage;

  Future<void> saveStudentEmail(String email) {
    return _storage.write(studentEmailKey, email);
  }

  String? getStudentEmail() => _storage.read<String>(studentEmailKey);

  Future<void> clearSession() async {
    await _storage.remove(studentEmailKey);
  }
}

