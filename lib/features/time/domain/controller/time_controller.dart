import 'package:control_parental/features/time/domain/models/time_model.dart';

class ScreenTimeController {
  ScreenTimeLimits limits = ScreenTimeLimits(
    dailyLimitMinutes: 120, // 2 horas por defecto
    appLimits: {
      "YouTube": 30,
      "TikTok": 0, // bloqueado
      "Juegos": 60,
    },
  );

  int get remainingMinutes {
    // Aquí puedes calcular lo que queda según uso real
    int used = 50; // ejemplo
    return limits.dailyLimitMinutes - used;
  }

  void updateDailyLimit(int minutes) {
    limits.dailyLimitMinutes = minutes;
  }

  void updateAppLimit(String app, int minutes) {
    limits.appLimits[app] = minutes;
  }
}
