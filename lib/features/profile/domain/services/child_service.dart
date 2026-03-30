import 'package:control_parental/core/storage/child_storage.dart';
import 'package:control_parental/features/profile/domain/model/child_model.dart';

class ChildService {
  List<Child> _children = [];

  List<Child> getChildren() {
    return _children;
  }

  Future<void> loadChildren() async {
    _children = await ChildStorage.loadChildren();
  }

  Future<Child> addChild({
    required String name,
    required int age,
    required int avatarIndex,
    String? linkCode,
    String? deviceName,
  }) async {
    final child = Child(
      name: name,
      age: age,
      avatarIndex: avatarIndex,
      linkCode: linkCode,
      deviceName: deviceName,
    );

    _children.add(child);
    await ChildStorage.saveChildren(_children);
    return child;
  }

  bool hasChildren() {
    return _children.isNotEmpty;
  }

  Child? getFirstChild() {
    if (_children.isEmpty) return null;
    return _children.first;
  }

  Future<void> editChild(
    Child child, {
    required String name,
    required int age,
    required int avatarIndex,
  }) async {
    final index = _children.indexOf(child);

    if (index == -1) return;

    _children[index] = Child(
      name: name,
      age: age,
      avatarIndex: avatarIndex,
      linkCode: child.linkCode,
      deviceName: child.deviceName,
    );
    await ChildStorage.saveChildren(_children);
  }

  Future<void> removeChild(Child child) async {
    _children.remove(child);
    await ChildStorage.saveChildren(_children);
  }
}
