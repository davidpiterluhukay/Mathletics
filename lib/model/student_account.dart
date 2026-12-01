class StudentAccount {
  const StudentAccount({
    required this.nisn,
    required this.firstName,
    required this.lastName,
    required this.grade,
    required this.gender,
    required this.phone,
    required this.email,
    required this.photo,
    required this.schoolId,
    required this.schoolName,
  });

  final String nisn;
  final String firstName;
  final String lastName;
  final String grade;
  final String gender;
  final String phone;
  final String email;
  final String photo;
  final String schoolId;
  final String schoolName;

  String get fullName => '$firstName $lastName'.trim();

  factory StudentAccount.fromJson(Map<String, dynamic> json) {
    return StudentAccount(
      nisn: json['student_nisn']?.toString() ?? '',
      firstName: json['student_firstname']?.toString() ?? '',
      lastName: json['student_lastname']?.toString() ?? '',
      grade: json['student_grade']?.toString() ?? '',
      gender: json['student_gender']?.toString() ?? '',
      phone: json['student_phone']?.toString() ?? '',
      email: json['student_email']?.toString() ?? '',
      photo: json['student_photo']?.toString() ?? '',
      schoolId: json['school_id']?.toString() ?? '',
      schoolName: json['school_name']?.toString() ?? '',
    );
  }
}

class LoginResult {
  const LoginResult({
    required this.success,
    required this.message,
    this.account,
  });

  final bool success;
  final String message;
  final StudentAccount? account;

  factory LoginResult.fromJson(Map<String, dynamic> json) {
    final successValue = json['success'];
    final isSuccess = successValue == 1 || successValue == '1';
    final data = json['data'];

    return LoginResult(
      success: isSuccess,
      message: json['message']?.toString() ?? '',
      account: isSuccess && data is Map<String, dynamic>
          ? StudentAccount.fromJson(data)
          : null,
    );
  }
}

