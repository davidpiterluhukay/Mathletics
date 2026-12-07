class StudentProfile {
  const StudentProfile({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.gender,
    required this.schoolName,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String gender;
  final String schoolName;

  String get fullName => '$firstName $lastName'.trim();

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      firstName: json['student_firstname']?.toString() ?? '',
      lastName: json['student_lastname']?.toString() ?? '',
      email: json['student_email']?.toString() ?? '',
      gender: json['student_gender']?.toString() ?? '',
      schoolName: json['school_name']?.toString() ?? '',
    );
  }
}

class StudentProfileResult {
  const StudentProfileResult({required this.success, this.profile});

  final bool success;
  final StudentProfile? profile;

  factory StudentProfileResult.fromJson(Map<String, dynamic> json) {
    final successValue = json['success'];
    final success = successValue == 1 || successValue == '1';
    final data = json['data'];

    return StudentProfileResult(
      success: success,
      profile: success && data is Map<String, dynamic>
          ? StudentProfile.fromJson(data)
          : null,
    );
  }
}
