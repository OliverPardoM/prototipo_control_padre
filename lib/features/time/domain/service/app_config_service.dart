// lib/features/time/data/repositories/app_config_repository.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/app_config_model.dart';

class AppConfigRepository {
  static const String _prefsKey = 'app_configurations';

  Future<void> saveAppConfiguration(AppConfigModel config) async {
    final prefs = await SharedPreferences.getInstance();
    final String? existingData = prefs.getString(_prefsKey);
    Map<String, dynamic> allConfigs = {};

    if (existingData != null) {
      allConfigs = Map<String, dynamic>.from(json.decode(existingData));
    }

    allConfigs[config.appName] = config.toJson();
    await prefs.setString(_prefsKey, json.encode(allConfigs));
  }

  Future<AppConfigModel?> getAppConfiguration(String appName) async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_prefsKey);

    if (data != null) {
      final Map<String, dynamic> allConfigs = Map<String, dynamic>.from(
        json.decode(data),
      );
      if (allConfigs.containsKey(appName)) {
        return AppConfigModel.fromJson(allConfigs[appName]);
      }
    }
    return null;
  }

  Future<Map<String, AppConfigModel>> getAllConfigurations() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_prefsKey);

    if (data != null) {
      final Map<String, dynamic> allConfigs = Map<String, dynamic>.from(
        json.decode(data),
      );
      return allConfigs.map(
        (key, value) => MapEntry(key, AppConfigModel.fromJson(value)),
      );
    }
    return {};
  }
}
