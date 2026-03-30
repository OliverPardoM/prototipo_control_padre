// lib/features/activity_report/providers/activity_report_provider.dart

import 'package:control_parental/features/dashboard/domain/models/activity_report.dart';
import 'package:flutter/material.dart';

/// Rutas centralizadas de los assets de íconos.
/// Si en el futuro cambias la ubicación, solo edita aquí.
class _AppIcons {
  static const google = 'assets/icons/google.png';
  static const instagram = 'assets/icons/instagram.png';
  static const whatsapp = 'assets/icons/whatsapp.png';
  static const tiktok = 'assets/icons/tiktok.png';
}

/// Provider para manejar el estado del reporte de actividad.
class ActivityReportProvider extends ChangeNotifier {
  ReportPeriod _selectedPeriod = ReportPeriod.today;
  bool _isLoading = false;

  ReportPeriod get selectedPeriod => _selectedPeriod;
  bool get isLoading => _isLoading;

  ActivityReport get currentReport => _getMockReport(_selectedPeriod);

  Future<void> setPeriod(ReportPeriod period) async {
    if (_selectedPeriod == period) return;
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 600));
    _selectedPeriod = period;
    _isLoading = false;
    notifyListeners();
  }

  ActivityReport _getMockReport(ReportPeriod period) {
    switch (period) {
      case ReportPeriod.today:
        return _todayReport();
      case ReportPeriod.last7Days:
        return _last7DaysReport();
      case ReportPeriod.last30Days:
        return _last30DaysReport();
    }
  }

  // ── HOY ────────────────────────────────────────
  ActivityReport _todayReport() {
    return ActivityReport(
      period: ReportPeriod.today,
      totalUsage: const Duration(hours: 3, minutes: 45),
      dailyLimit: const Duration(hours: 4),
      appStats: const [
        AppUsageStat(
          appName: 'TikTok',
          packageName: 'com.zhiliaoapp.musically',
          usageTime: Duration(hours: 1, minutes: 20),
          percentage: 35.6,
          iconAsset: _AppIcons.tiktok,
        ),
        AppUsageStat(
          appName: 'WhatsApp',
          packageName: 'com.whatsapp',
          usageTime: Duration(hours: 1, minutes: 5),
          percentage: 28.9,
          iconAsset: _AppIcons.whatsapp,
        ),
        AppUsageStat(
          appName: 'Instagram',
          packageName: 'com.instagram.android',
          usageTime: Duration(minutes: 40),
          percentage: 17.8,
          iconAsset: _AppIcons.instagram,
        ),
        AppUsageStat(
          appName: 'Google',
          packageName: 'com.google.android.googlequicksearchbox',
          usageTime: Duration(minutes: 25),
          percentage: 11.1,
          iconAsset: _AppIcons.google,
        ),
        AppUsageStat(
          appName: 'TikTok',
          packageName: 'com.zhiliaoapp.musically.lite',
          usageTime: Duration(minutes: 15),
          percentage: 6.6,
          iconAsset: _AppIcons.tiktok,
        ),
      ],
      activityHistory: [
        ActivityEntry(
          timestamp: DateTime.now().subtract(const Duration(hours: 1)),
          appName: 'TikTok',
          iconAsset: _AppIcons.tiktok,
          sessionDuration: const Duration(minutes: 35),
        ),
        ActivityEntry(
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
          appName: 'Instagram',
          iconAsset: _AppIcons.instagram,
          sessionDuration: const Duration(minutes: 50),
        ),
        ActivityEntry(
          timestamp: DateTime.now().subtract(const Duration(hours: 3)),
          appName: 'WhatsApp',
          iconAsset: _AppIcons.whatsapp,
          sessionDuration: const Duration(minutes: 20),
        ),
        ActivityEntry(
          timestamp: DateTime.now().subtract(const Duration(hours: 4)),
          appName: 'Google',
          iconAsset: _AppIcons.google,
          sessionDuration: const Duration(minutes: 15),
        ),
        ActivityEntry(
          timestamp: DateTime.now().subtract(const Duration(hours: 5)),
          appName: 'WhatsApp',
          iconAsset: _AppIcons.whatsapp,
          sessionDuration: const Duration(minutes: 25),
        ),
      ],
    );
  }

  // ── ÚLTIMOS 7 DÍAS ─────────────────────────────
  ActivityReport _last7DaysReport() {
    return ActivityReport(
      period: ReportPeriod.last7Days,
      totalUsage: const Duration(hours: 22, minutes: 30),
      dailyLimit: const Duration(hours: 4),
      appStats: const [
        AppUsageStat(
          appName: 'TikTok',
          packageName: 'com.zhiliaoapp.musically',
          usageTime: Duration(hours: 8, minutes: 10),
          percentage: 36.3,
          iconAsset: _AppIcons.tiktok,
        ),
        AppUsageStat(
          appName: 'Instagram',
          packageName: 'com.instagram.android',
          usageTime: Duration(hours: 6, minutes: 45),
          percentage: 30.0,
          iconAsset: _AppIcons.instagram,
        ),
        AppUsageStat(
          appName: 'WhatsApp',
          packageName: 'com.whatsapp',
          usageTime: Duration(hours: 3, minutes: 20),
          percentage: 14.8,
          iconAsset: _AppIcons.whatsapp,
        ),
        AppUsageStat(
          appName: 'Google',
          packageName: 'com.google.android.googlequicksearchbox',
          usageTime: Duration(hours: 2, minutes: 30),
          percentage: 11.1,
          iconAsset: _AppIcons.google,
        ),
        AppUsageStat(
          appName: 'Instagram',
          packageName: 'com.instagram.android.lite',
          usageTime: Duration(hours: 1, minutes: 45),
          percentage: 7.8,
          iconAsset: _AppIcons.instagram,
        ),
      ],
      activityHistory: [
        ActivityEntry(
          timestamp: DateTime.now().subtract(const Duration(days: 1)),
          appName: 'TikTok',
          iconAsset: _AppIcons.tiktok,
          sessionDuration: const Duration(hours: 1, minutes: 20),
        ),
        ActivityEntry(
          timestamp: DateTime.now().subtract(const Duration(days: 2)),
          appName: 'Instagram',
          iconAsset: _AppIcons.instagram,
          sessionDuration: const Duration(hours: 2),
        ),
        ActivityEntry(
          timestamp: DateTime.now().subtract(const Duration(days: 3)),
          appName: 'WhatsApp',
          iconAsset: _AppIcons.whatsapp,
          sessionDuration: const Duration(hours: 1, minutes: 45),
        ),
        ActivityEntry(
          timestamp: DateTime.now().subtract(const Duration(days: 4)),
          appName: 'Google',
          iconAsset: _AppIcons.google,
          sessionDuration: const Duration(minutes: 40),
        ),
        ActivityEntry(
          timestamp: DateTime.now().subtract(const Duration(days: 5)),
          appName: 'TikTok',
          iconAsset: _AppIcons.tiktok,
          sessionDuration: const Duration(hours: 1, minutes: 10),
        ),
        ActivityEntry(
          timestamp: DateTime.now().subtract(const Duration(days: 6)),
          appName: 'Instagram',
          iconAsset: _AppIcons.instagram,
          sessionDuration: const Duration(minutes: 55),
        ),
      ],
    );
  }

  // ── ÚLTIMOS 30 DÍAS ────────────────────────────
  ActivityReport _last30DaysReport() {
    return ActivityReport(
      period: ReportPeriod.last30Days,
      totalUsage: const Duration(hours: 98, minutes: 15),
      dailyLimit: const Duration(hours: 4),
      appStats: const [
        AppUsageStat(
          appName: 'TikTok',
          packageName: 'com.zhiliaoapp.musically',
          usageTime: Duration(hours: 35, minutes: 30),
          percentage: 36.1,
          iconAsset: _AppIcons.tiktok,
        ),
        AppUsageStat(
          appName: 'Instagram',
          packageName: 'com.instagram.android',
          usageTime: Duration(hours: 28, minutes: 45),
          percentage: 29.3,
          iconAsset: _AppIcons.instagram,
        ),
        AppUsageStat(
          appName: 'WhatsApp',
          packageName: 'com.whatsapp',
          usageTime: Duration(hours: 15, minutes: 20),
          percentage: 15.6,
          iconAsset: _AppIcons.whatsapp,
        ),
        AppUsageStat(
          appName: 'Google',
          packageName: 'com.google.android.googlequicksearchbox',
          usageTime: Duration(hours: 10, minutes: 10),
          percentage: 10.4,
          iconAsset: _AppIcons.google,
        ),
        AppUsageStat(
          appName: 'TikTok',
          packageName: 'com.zhiliaoapp.musically.lite',
          usageTime: Duration(hours: 5, minutes: 0),
          percentage: 5.1,
          iconAsset: _AppIcons.tiktok,
        ),
        AppUsageStat(
          appName: 'Instagram',
          packageName: 'com.instagram.android.lite',
          usageTime: Duration(hours: 3, minutes: 30),
          percentage: 3.5,
          iconAsset: _AppIcons.instagram,
        ),
      ],
      activityHistory: [
        ActivityEntry(
          timestamp: DateTime.now().subtract(const Duration(days: 2)),
          appName: 'TikTok',
          iconAsset: _AppIcons.tiktok,
          sessionDuration: const Duration(hours: 2),
        ),
        ActivityEntry(
          timestamp: DateTime.now().subtract(const Duration(days: 5)),
          appName: 'WhatsApp',
          iconAsset: _AppIcons.whatsapp,
          sessionDuration: const Duration(hours: 3, minutes: 15),
        ),
        ActivityEntry(
          timestamp: DateTime.now().subtract(const Duration(days: 8)),
          appName: 'Instagram',
          iconAsset: _AppIcons.instagram,
          sessionDuration: const Duration(hours: 1, minutes: 45),
        ),
        ActivityEntry(
          timestamp: DateTime.now().subtract(const Duration(days: 12)),
          appName: 'Google',
          iconAsset: _AppIcons.google,
          sessionDuration: const Duration(hours: 1),
        ),
        ActivityEntry(
          timestamp: DateTime.now().subtract(const Duration(days: 15)),
          appName: 'TikTok',
          iconAsset: _AppIcons.tiktok,
          sessionDuration: const Duration(minutes: 45),
        ),
        ActivityEntry(
          timestamp: DateTime.now().subtract(const Duration(days: 20)),
          appName: 'WhatsApp',
          iconAsset: _AppIcons.whatsapp,
          sessionDuration: const Duration(minutes: 30),
        ),
        ActivityEntry(
          timestamp: DateTime.now().subtract(const Duration(days: 25)),
          appName: 'Instagram',
          iconAsset: _AppIcons.instagram,
          sessionDuration: const Duration(hours: 1, minutes: 30),
        ),
      ],
    );
  }
}
