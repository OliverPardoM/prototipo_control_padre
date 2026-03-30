class AppModel {
  final String name;
  final String icon;
  final String age;
  final String usage;
  final bool locked;

  AppModel({
    required this.name,
    required this.icon,
    required this.age,
    required this.usage,
    this.locked = false,
  });
}
