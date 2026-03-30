// lib/features/notifications/domain/models/notification_model.dart

enum NotificationType { time, blocked, content }

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime timestamp;
  bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    this.isRead = false,
  });

  // Helpers de presentación
  String get typeLabel => switch (type) {
    NotificationType.time => 'Tiempo',
    NotificationType.blocked => 'Bloqueo',
    NotificationType.content => 'Contenido',
  };
}
