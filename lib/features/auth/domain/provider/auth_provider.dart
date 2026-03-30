import 'package:control_parental/core/storage/local_storage.dart';
import 'package:control_parental/features/auth/domain/models/user_model.dart';
import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _isLoggedIn = false;
  bool _isLoading = false;

  User? get user => _user;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);

      await Future.delayed(const Duration(seconds: 2));
      await LocalStorage.clearUser();
      final id = "user_${DateTime.now().millisecondsSinceEpoch}";

      _user = User(id: id, name: name, email: email);
      await LocalStorage.saveUser(
        id: _user!.id,
        name: _user!.name,
        email: _user!.email,
        password: password,
      );

      notifyListeners();
      return true;
    } catch (e) {
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadUser() async {
    final data = await LocalStorage.getUser();

    if (data != null) {
      _user = User(id: data["id"]!, name: data["name"]!, email: data["email"]!);

      _isLoggedIn = true;
      notifyListeners();
    }
  }

  Future<bool> login({required String email, required String password}) async {
    try {
      _setLoading(true);

      await Future.delayed(const Duration(seconds: 2));
      final data = await LocalStorage.getUser();
      if (data == null) {
        return false;
      }
      if (data["email"] != email || data["password"] != password) {
        return false;
      }
      _isLoggedIn = true;
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    notifyListeners();
  }

  Future<void> updateUser({String? name, String? email}) async {
    if (_user == null) return;

    _user = _user!.copyWith(name: name, email: email);
    await LocalStorage.updateUser(name: _user!.name, email: _user!.email);
    notifyListeners();
  }

  Future<bool> updatePassword({
    required String newPassoword,
    required String oldPassword,
  }) async {
    _setLoading(true);
    try {
      final data = await LocalStorage.getUser();
      if (data == null) {
        return false;
      }
      if (data["password"] != oldPassword) {
        return false;
      }

      await LocalStorage.updatePassword(password: newPassoword);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    } finally {
      _setLoading(false);
    }
  }
}
