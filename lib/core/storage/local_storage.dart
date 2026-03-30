import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  static const _userId = "user_id";
  static const _userName = "user_name";
  static const _userEmail = "user_email";
  static const _userPassword = "user_password";
  static const _isLogged = "is_logged";

  static Future<void> saveUser({
    required String id,
    required String name,
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_userId, id);
    await prefs.setString(_userName, name);
    await prefs.setString(_userEmail, email);
    await prefs.setString(_userPassword, password);
    await prefs.setBool(_isLogged, true);
  }

  static Future<void> updateUser({
    required String name,
    required String email,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userName, name);
    await prefs.setString(_userEmail, email);
  }

  static Future<void> updatePassword({required String password}) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_userPassword, password);
  }

  static Future<Map<String, String>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();

    final id = prefs.getString(_userId);
    final name = prefs.getString(_userName);
    final email = prefs.getString(_userEmail);
    final password = prefs.getString(_userPassword);
    final logged = prefs.getBool(_isLogged) ?? false;

    if (!logged ||
        id == null ||
        name == null ||
        email == null ||
        password == null) {
      return null;
    }

    return {"id": id, "name": name, "email": email, "password": password};
  }

  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
