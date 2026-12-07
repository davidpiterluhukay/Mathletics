class PracticeQuestionModel {
  const PracticeQuestionModel({
    required this.id,
    required this.name,
    required this.description,
  });

  final String id;
  final String name;
  final String description;

  String get readableDescription =>
      description.replaceAll(RegExp(r'<[^>]*>'), '').trim();

  factory PracticeQuestionModel.fromJson(Map<String, dynamic> json) {
    return PracticeQuestionModel(
      id: json['id']?.toString() ?? '',
      name: json['model_basic_name']?.toString() ?? '',
      description: json['model_basic_description']?.toString() ?? '',
    );
  }
}
