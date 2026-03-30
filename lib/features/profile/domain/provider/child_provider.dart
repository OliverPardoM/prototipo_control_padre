import 'package:flutter/material.dart';
import 'package:control_parental/features/profile/domain/model/child_model.dart';
import 'package:control_parental/features/profile/domain/services/child_service.dart';

class ChildProvider extends ChangeNotifier {
  final ChildService _childService = ChildService();

  List<Child> get children => _childService.getChildren();

  bool get hasChildren => _childService.hasChildren();

  Child? get firstChild => _childService.getFirstChild();
  Child? _selectedChild;
  Child? get selectedChild => _selectedChild;

  Future<void> loadChildren() async {
    await _childService.loadChildren();

    if (_childService.hasChildren()) {
      _selectedChild = _childService.getFirstChild();
    }

    notifyListeners();
  }

  // Añadir hijo
  Future<void> addChild({
    required String name,
    required int age,
    required int avatarIndex,
    String? linkCode,
    String? deviceName,
  }) async {
    final child = await _childService.addChild(
      name: name,
      age: age,
      avatarIndex: avatarIndex,
      linkCode: linkCode,
      deviceName: deviceName,
    );

    if (_selectedChild == null) {
      _selectedChild = child;
    }

    notifyListeners(); // Notifica a todos los listeners
  }

  void selectChild(Child child) {
    _selectedChild = child;
    notifyListeners();
  }

  // Editar hijo
  void editChild(
    Child child, {
    required String name,
    required int age,
    required int avatarIndex,
  }) {
    _childService.editChild(
      child,
      name: name,
      age: age,
      avatarIndex: avatarIndex,
    );
    if (_selectedChild == child) {
      _selectedChild = children.firstWhere(
        (c) => c.name == name && c.age == age,
        orElse: () => child,
      );
    }
    notifyListeners();
  }

  // Eliminar hijo
  Future<void> removeChild(Child child) async {
    await _childService.removeChild(child);
    if (_selectedChild == child) {
      _selectedChild = children.isNotEmpty ? children.first : null;
    }
    notifyListeners();
  }
}
