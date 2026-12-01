class AppProfile {
  const AppProfile({
    required this.appName,
    required this.appDescription,
    required this.appSlogan,
    required this.appBackdrop,
    required this.appPattern,
    required this.appMascot1,
    required this.appMascot2,
    required this.appMascot3,
    required this.appSponsor,
  });

  final String appName;
  final String appDescription;
  final String appSlogan;
  final String appBackdrop;
  final String appPattern;
  final String appMascot1;
  final String appMascot2;
  final String appMascot3;
  final String appSponsor;

  factory AppProfile.fromJson(Map<String, dynamic> json) {
    return AppProfile(
      appName: json['app_name'] as String? ?? '',
      appDescription: json['app_description'] as String? ?? '',
      appSlogan: json['app_slogan'] as String? ?? '',
      appBackdrop: json['app_backdrop'] as String? ?? '',
      appPattern: json['app_pattern'] as String? ?? '',
      appMascot1: json['app_maskot_1'] as String? ?? '',
      appMascot2: json['app_maskot_2'] as String? ?? '',
      appMascot3: json['app_maskot_3'] as String? ?? '',
      appSponsor: json['app_sponsor'] as String? ?? '',
    );
  }
}

