class StudentRegistration {
  const StudentRegistration({
    required this.nisn,
    required this.firstName,
    required this.lastName,
    required this.grade,
    required this.gender,
    required this.phone,
    required this.email,
    required this.password,
    required this.pin,
    required this.schoolId,
  });

  final String nisn;
  final String firstName;
  final String lastName;
  final int grade;
  // API/database enum values: Male or Female.
  final String gender;
  final String phone;
  final String email;
  final String password;
  final String pin;
  final int schoolId;

  Map<String, dynamic> toJson() => {
        'student_nisn': nisn,
        'student_firstname': firstName,
        'student_lastname': lastName,
        'student_grade': grade.toString(),
        'student_gender': gender,
        'student_phone': phone,
        'student_email': email,
        'student_password': password,
        'student_pin': pin,
        'school_id': schoolId.toString(),
      };
}

class RegistrationResult {
  const RegistrationResult({required this.success, required this.message});

  final bool success;
  final String message;

  factory RegistrationResult.fromJson(Map<String, dynamic> json) {
    final successValue = json['success'];
    return RegistrationResult(
      success: successValue == 1 || successValue == '1',
      message: json['message'] as String? ?? '',
    );
  }
}

