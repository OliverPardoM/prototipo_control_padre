// lib/features/time/domain/models/app_config_model.dart
enum AppAccessType { alwaysAvailable, alwaysBlocked, timeLimit }

class AppConfigModel {
  final String appName;
  final AppAccessType accessType;
  final Duration? timeLimit; // solo aplica si accessType es timeLimit
  final DateTime? lastUpdated;

  AppConfigModel({
    required this.appName,
    required this.accessType,
    this.timeLimit,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  AppConfigModel copyWith({
    AppAccessType? accessType,
    Duration? timeLimit,
    DateTime? lastUpdated,
  }) {
    return AppConfigModel(
      appName: appName,
      accessType: accessType ?? this.accessType,
      timeLimit: timeLimit ?? this.timeLimit,
      lastUpdated: lastUpdated ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'appName': appName,
    'accessType': accessType.index,
    'timeLimit': timeLimit?.inMinutes,
    'lastUpdated': lastUpdated?.toIso8601String(),
  };

  factory AppConfigModel.fromJson(Map<String, dynamic> json) {
    return AppConfigModel(
      appName: json['appName'],
      accessType: AppAccessType.values[json['accessType']],
      timeLimit: json['timeLimit'] != null
          ? Duration(minutes: json['timeLimit'])
          : null,
      lastUpdated: DateTime.parse(json['lastUpdated']),
    );
  }
}
