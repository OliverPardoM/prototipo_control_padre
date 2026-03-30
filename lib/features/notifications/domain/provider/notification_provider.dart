// lib/features/notifications/domain/provider/notification_provider.dart

import 'package:flutter/material.dart';
import '../models/notification_model.dart';

class NotificationProvider extends ChangeNotifier {
  final List<NotificationModel> _notifications = [];

  List<NotificationModel> get notifications =>
      List.unmodifiable(_notifications.reversed.toList());

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // ── API pública ────────────────────────────────────────────────────────────

  void addNotification({
    required String title,
    required String message,
    required NotificationType type,
  }) {
    _notifications.add(
      NotificationModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        message: message,
        type: type,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void markAllAsRead() {
    for (final n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index].isRead = true;
      notifyListeners();
    }
  }

  void removeNotification(String id) {
    _notifications.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  void clearAll() {
    _notifications.clear();
    notifyListeners();
  }

  // ── Métodos de simulación (RF10) ───────────────────────────────────────────

  void addTimeExceededNotification({String childName = 'Tu hijo'}) {
    addNotification(
      title: 'Tiempo superado',
      message:
          '$childName ha superado el tiempo de pantalla permitido para hoy.',
      type: NotificationType.time,
    );
  }

  void addDeviceBlockedNotification({String childName = 'Tu hijo'}) {
    addNotification(
      title: ' Dispositivo bloqueado',
      message:
          'El dispositivo de $childName fue bloqueado automáticamente por exceder el límite.',
      type: NotificationType.blocked,
    );
  }

  void addRestrictedContentNotification({String childName = 'Tu hijo'}) {
    addNotification(
      title: ' Contenido restringido',
      message:
          '$childName intentó acceder a contenido no permitido. El acceso fue bloqueado.',
      type: NotificationType.content,
    );
  }
}
