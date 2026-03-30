import 'dart:math';

class Child {
  final String id;
  final String name;
  final int age;
  final int avatarIndex;
  final String? linkCode;
  final String? deviceName;

  Child({
    String? id,
    required this.name,
    required this.age,
    required this.avatarIndex,
    this.linkCode,
    this.deviceName,
  }) : id = id ?? _generateId();
  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "age": age,
      "avatarIndex": avatarIndex,
      "linkCode": linkCode,
      "deviceName": deviceName,
    };
  }

  factory Child.fromJson(Map<String, dynamic> json) {
    return Child(
      name: json["name"],
      age: json["age"],
      avatarIndex: json["avatarIndex"],
      linkCode: json["linkCode"],
      deviceName: json["deviceName"],
    );
  }
  static String _generateId() {
    final random = Random().nextInt(99999);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return "$timestamp$random";
  }
}
