import 'package:control_parental/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/models/notification_model.dart';
import '../../domain/provider/notification_provider.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = Theme.of(context).extension<CustomColors>()!;

    return Scaffold(
      backgroundColor: customColors.background,
      appBar: AppBar(
        backgroundColor: customColors.background,

        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: customColors.foreground),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Notificaciones',
          style: theme.textTheme.headlineLarge?.copyWith(
            /* color: colorScheme.onPrimary, */
            fontSize: AppTheme.textHeadline,
          ),
        ),
        actions: [
          Consumer<NotificationProvider>(
            builder: (_, provider, __) {
              if (provider.notifications.isEmpty) return const SizedBox();
              return PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) {
                  if (value == 'read_all') provider.markAllAsRead();
                  if (value == 'clear_all') provider.clearAll();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'read_all',
                    child: Text('Marcar todo como leído'),
                  ),
                  PopupMenuItem(
                    value: 'clear_all',
                    child: Text('Limpiar todo'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      // ── Botones de simulación (quítalos en producción) ─────────────────────
      bottomNavigationBar: _SimulationBar(),
      body: Consumer<NotificationProvider>(
        builder: (context, provider, _) {
          if (provider.notifications.isEmpty) {
            return _EmptyState(theme: theme);
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: provider.notifications.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final notif = provider.notifications[index];
              return _NotificationCard(
                notification: notif,
                onTap: () => provider.markAsRead(notif.id),
                onDismiss: () => provider.removeNotification(notif.id),
              );
            },
          );
        },
      ),
    );
  }
}

// ── Card individual ────────────────────────────────────────────────────────

class _NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _NotificationCard({
    required this.notification,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final config = _typeConfig(notification.type);
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismiss(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline, color: theme.colorScheme.error),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: notification.isRead
                ? theme.colorScheme.surface
                : config.bgColor.withOpacity(0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: notification.isRead
                  ? theme.colorScheme.outlineVariant
                  : config.bgColor.withOpacity(0.35),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icono tipo
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: config.bgColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(config.icon, color: config.bgColor, size: 22),
              ),
              const SizedBox(width: 14),

              // Contenido
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: notification.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: config.bgColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.message,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        // Badge tipo
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: config.bgColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            notification.typeLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: config.bgColor,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          _formatTime(notification.timestamp),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Ahora';
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Hace ${diff.inHours} h';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  _TypeConfig _typeConfig(NotificationType type) => switch (type) {
    NotificationType.time => _TypeConfig(
      icon: Icons.timer_outlined,
      bgColor: const Color(0xFFFF9800),
    ),
    NotificationType.blocked => _TypeConfig(
      icon: Icons.lock_outline_rounded,
      bgColor: const Color(0xFFF44336),
    ),
    NotificationType.content => _TypeConfig(
      icon: Icons.block_rounded,
      bgColor: const Color(0xFF9C27B0),
    ),
  };
}

class _TypeConfig {
  final IconData icon;
  final Color bgColor;
  const _TypeConfig({required this.icon, required this.bgColor});
}

// ── Estado vacío ───────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final ThemeData theme;
  const _EmptyState({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none_rounded,
            size: 72,
            color: theme.colorScheme.outlineVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'Sin notificaciones',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Aquí aparecerán las alertas\nde actividad de tus hijos.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.outlineVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Barra de simulación (solo desarrollo) ─────────────────────────────────

class _SimulationBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.read<NotificationProvider>();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Simulación (quitar en producción)',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _SimButton(
                    label: '⏰ Tiempo',
                    color: const Color(0xFFFF9800),
                    onTap: provider.addTimeExceededNotification,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SimButton(
                    label: '🔒 Bloqueo',
                    color: const Color(0xFFF44336),
                    onTap: provider.addDeviceBlockedNotification,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SimButton(
                    label: '🚫 Contenido',
                    color: const Color(0xFF9C27B0),
                    onTap: provider.addRestrictedContentNotification,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SimButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SimButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: color.withOpacity(0.12),
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 10),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      child: Text(label),
    );
  }
}
