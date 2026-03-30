// lib/features/activity_report/models/activity_report_models.dart

/// Periodos de filtro disponibles para el reporte
enum ReportPeriod {
  today('Hoy', 1),
  last7Days('Últimos 7 días', 7),
  last30Days('Últimos 30 días', 30);

  final String label;
  final int days;

  const ReportPeriod(this.label, this.days);
}

/// Modelo para estadísticas de una aplicación específica
class AppUsageStat {
  final String appName;
  final String packageName;
  final Duration usageTime;
  final double percentage;

  /// Ruta del asset del ícono, ej: 'assets/icons/whatsapp.png'
  final String iconAsset;

  const AppUsageStat({
    required this.appName,
    required this.packageName,
    required this.usageTime,
    required this.percentage,
    required this.iconAsset,
  });

  /// Tiempo formateado como "Xh Ym"
  String get formattedTime {
    final hours = usageTime.inHours;
    final minutes = usageTime.inMinutes.remainder(60);
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m';
  }
}

/// Modelo para el historial de actividad (línea de tiempo)
class ActivityEntry {
  final DateTime timestamp;
  final String appName;

  /// Ruta del asset del ícono, ej: 'assets/icons/whatsapp.png'
  final String iconAsset;
  final Duration sessionDuration;

  const ActivityEntry({
    required this.timestamp,
    required this.appName,
    required this.iconAsset,
    required this.sessionDuration,
  });

  String get formattedDuration {
    final minutes = sessionDuration.inMinutes;
    if (minutes < 60) return '${minutes}m';
    final h = sessionDuration.inHours;
    final m = sessionDuration.inMinutes.remainder(60);
    return '${h}h ${m}m';
  }

  String get formattedTime {
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

/// Modelo principal del reporte de actividad
class ActivityReport {
  final ReportPeriod period;
  final Duration totalUsage;
  final Duration dailyLimit;
  final List<AppUsageStat> appStats;
  final List<ActivityEntry> activityHistory;

  const ActivityReport({
    required this.period,
    required this.totalUsage,
    required this.dailyLimit,
    required this.appStats,
    required this.activityHistory,
  });

  /// Tiempo restante del límite diario
  Duration get remainingTime {
    final remaining = dailyLimit - totalUsage;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Porcentaje de uso respecto al límite (0.0 - 1.0)
  double get usagePercentage {
    if (dailyLimit.inMinutes == 0) return 0;
    final pct = totalUsage.inMinutes / dailyLimit.inMinutes;
    return pct.clamp(0.0, 1.0);
  }

  /// Indica si se superó el límite diario
  bool get isLimitExceeded => totalUsage > dailyLimit;

  String get formattedTotalUsage {
    final h = totalUsage.inHours;
    final m = totalUsage.inMinutes.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }

  String get formattedDailyLimit {
    final h = dailyLimit.inHours;
    final m = dailyLimit.inMinutes.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }

  String get formattedRemaining {
    if (isLimitExceeded) return '0m';
    final r = remainingTime;
    final h = r.inHours;
    final m = r.inMinutes.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }
}
