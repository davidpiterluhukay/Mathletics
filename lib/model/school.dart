class School {
  const School({
    required this.id,
    required this.name,
    required this.npsn,
  });

  final int id;
  final String name;
  final String npsn;

  factory School.fromJson(Map<String, dynamic> json) {
    final idValue = json['id'];
    final id = idValue is int ? idValue : int.tryParse('$idValue');
    final name = json['school_name'] as String?;
    if (id == null || name == null || name.isEmpty) {
      throw const FormatException('Data sekolah tidak memiliki id atau nama.');
    }

    return School(
      id: id,
      name: name,
      npsn: json['school_npsn'] as String? ?? '',
    );
  }
}

