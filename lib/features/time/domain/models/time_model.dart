class ScreenTimeLimits {
  int dailyLimitMinutes;
  Map<String, int> appLimits; // nombre de app -> minutos

  ScreenTimeLimits({required this.dailyLimitMinutes, required this.appLimits});
}
