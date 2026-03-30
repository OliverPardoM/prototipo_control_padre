// lib/features/time/ui/widgets/app_item_tile.dart
import 'package:control_parental/core/theme/app_theme.dart';
import 'package:control_parental/features/time/domain/models/app_model.dart';
import 'package:control_parental/features/time/domain/models/app_config_model.dart';
import 'package:control_parental/features/time/domain/service/app_config_service.dart';
import 'package:control_parental/features/time/ui/widgets/app_config_modal.dart';

import 'package:flutter/material.dart';

class AppItemTile extends StatefulWidget {
  final AppModel app;

  const AppItemTile({super.key, required this.app});

  @override
  State<AppItemTile> createState() => _AppItemTileState();
}

class _AppItemTileState extends State<AppItemTile> {
  AppConfigModel? _currentConfig;
  final AppConfigRepository _repository = AppConfigRepository();

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    final config = await _repository.getAppConfiguration(widget.app.name);
    setState(() {
      _currentConfig = config;
    });
  }

  void _openConfig(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AppConfigSheet(
        app: widget.app,
        onConfigSaved: (newConfig) {
          setState(() {
            _currentConfig = newConfig;
          });
        },
      ),
    );
  }

  Color _getStatusColor() {
    if (_currentConfig == null) return Colors.grey;

    switch (_currentConfig!.accessType) {
      case AppAccessType.alwaysAvailable:
        return Colors.green;
      case AppAccessType.alwaysBlocked:
        return Colors.red;
      case AppAccessType.timeLimit:
        return Colors.blue;
    }
  }

  IconData _getStatusIcon() {
    if (_currentConfig == null) return Icons.lock_open;

    switch (_currentConfig!.accessType) {
      case AppAccessType.alwaysAvailable:
        return Icons.check_circle;
      case AppAccessType.alwaysBlocked:
        return Icons.block;
      case AppAccessType.timeLimit:
        return Icons.timer;
    }
  }

  // lib/features/time/ui/widgets/app_item_tile.dart

  String _getStatusText() {
    if (_currentConfig == null) return "Sin configurar";

    switch (_currentConfig!.accessType) {
      case AppAccessType.alwaysAvailable:
        return "Siempre disponible";
      case AppAccessType.alwaysBlocked:
        return "Bloqueado";
      case AppAccessType.timeLimit:
        final hours = _currentConfig!.timeLimit!.inHours;
        final minutes = _currentConfig!.timeLimit!.inMinutes.remainder(60);
        if (hours > 0 && minutes > 0) {
          return "$hours h $minutes min";
        } else if (hours > 0) {
          return "$hours horas";
        } else {
          return "$minutes minutos";
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => _openConfig(context),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(widget.app.icon, width: 40, height: 40),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        widget.app.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 6),
                    ],
                  ),
                  Text(
                    _getStatusText(),
                    style: TextStyle(color: _getStatusColor(), fontSize: 12),
                  ),
                ],
              ),
            ),

            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _getStatusColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_getStatusIcon(), color: _getStatusColor(), size: 18),
            ),

            const SizedBox(width: 8),

            const Icon(Icons.keyboard_arrow_down),
          ],
        ),
      ),
    );
  }
}
