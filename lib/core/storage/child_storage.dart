import 'dart:convert';
import 'package:control_parental/features/profile/domain/model/child_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChildStorage {
  static const _key = "children";

  static Future<void> saveChildren(List<Child> children) async {
    final prefs = await SharedPreferences.getInstance();

    final list = children.map((child) => jsonEncode(child.toJson())).toList();

    await prefs.setStringList(_key, list);
  }

  static Future<List<Child>> loadChildren() async {
    final prefs = await SharedPreferences.getInstance();

    final list = prefs.getStringList(_key);

    if (list == null) return [];

    return list.map((item) => Child.fromJson(jsonDecode(item))).toList();
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
