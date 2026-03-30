// lib/features/settings/ui/screen_limit_settings_page.dart

import 'package:control_parental/core/widgets/buttons/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:control_parental/core/theme/app_theme.dart';

class ScreenLimitSettingsPage extends StatefulWidget {
  const ScreenLimitSettingsPage({super.key});

  @override
  State<ScreenLimitSettingsPage> createState() =>
      _ScreenLimitSettingsPageState();
}

class _ScreenLimitSettingsPageState extends State<ScreenLimitSettingsPage> {
  TimeOfDay _selectedDailyLimit = const TimeOfDay(hour: 2, minute: 0);
  TimeOfDay _selectedStartTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _selectedEndTime = const TimeOfDay(hour: 20, minute: 0);

  bool _enableBedtimeMode = false;
  bool _enableSchoolMode = false;
  bool _enableWeekendExtension = true;

  int _selectedBreakInterval = 60;
  int _selectedBreakDuration = 10;

  RangeValues _activeHoursRange = const RangeValues(8, 20);

  final Set<int> _selectedDays = {1, 2, 3, 4, 5};

  final List<String> _weekDays = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
  final List<String> _weekDaysFull = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = Theme.of(context).extension<CustomColors>()!;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: customColors.background,
      appBar: AppBar(
        backgroundColor: customColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: customColors.foreground),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Límite de Pantalla',
          style: theme.textTheme.headlineLarge?.copyWith(
            fontSize: AppTheme.textHeadline,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryCard(theme, colorScheme),

            const SizedBox(height: 20),

            _buildSectionTitle(context, 'Límite diario', Icons.timer_outlined),
            const SizedBox(height: 12),
            _buildDailyLimitCard(theme, colorScheme, customColors),

            const SizedBox(height: 20),

            _buildSectionTitle(
              context,
              'Horario permitido',
              Icons.schedule_outlined,
            ),
            const SizedBox(height: 12),
            _buildTimeRangeCard(theme, colorScheme, customColors),

            const SizedBox(height: 20),

            _buildSectionTitle(
              context,
              'Días de aplicación',
              Icons.calendar_today_outlined,
            ),
            const SizedBox(height: 12),
            _buildWeekDaysSelector(theme, colorScheme),

            const SizedBox(height: 20),

            _buildSectionTitle(
              context,
              'Modos especiales',
              Icons.star_outlined,
            ),
            const SizedBox(height: 12),
            _buildSpecialModesCard(theme, colorScheme),

            const SizedBox(height: 20),

            _buildSectionTitle(context, 'Aplicaciones', Icons.apps_outlined),
            const SizedBox(height: 12),
            _buildAppsConfigCard(theme, colorScheme),

            const SizedBox(height: 28),

            _buildSaveButton(theme, colorScheme),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(ThemeData theme, ColorScheme colorScheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colorScheme.primary, colorScheme.secondary],
        ),
        borderRadius: BorderRadius.circular(AppTheme.baseRadius * 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tiempo restante hoy',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onPrimary.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatTimeLeft(),
                style: theme.textTheme.displayLarge?.copyWith(
                  color: colorScheme.onPrimary,
                  fontSize: AppTheme.textDisplay,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'horas',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onPrimary.withOpacity(0.8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: 0.35,
            backgroundColor: colorScheme.onPrimary.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(colorScheme.onPrimary),
            minHeight: 8,
            borderRadius: BorderRadius.circular(AppTheme.baseRadius - 6),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Usado: ${_formatTimeUsed()}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onPrimary.withOpacity(0.7),
                ),
              ),
              Text(
                'Disponible: ${_formatTimeLeft()}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onPrimary.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, IconData icon) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, size: 20, color: colorScheme.primary),
        const SizedBox(width: 8),
        Text(title, style: theme.textTheme.titleLarge),
      ],
    );
  }

  Widget _buildDailyLimitCard(
    ThemeData theme,
    ColorScheme colorScheme,
    CustomColors customColors,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Tiempo máximo diario', style: theme.textTheme.bodyLarge),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppTheme.baseRadius),
                    border: Border.all(
                      color: colorScheme.primary.withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    '${_selectedDailyLimit.hour}h ${_selectedDailyLimit.minute}min',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildTimePickerButton(
                    theme: theme,
                    colorScheme: colorScheme,
                    label: 'Horas',
                    value: _selectedDailyLimit.hour,
                    onIncrement: () {
                      setState(() {
                        if (_selectedDailyLimit.hour < 23) {
                          _selectedDailyLimit = TimeOfDay(
                            hour: _selectedDailyLimit.hour + 1,
                            minute: _selectedDailyLimit.minute,
                          );
                        }
                      });
                    },
                    onDecrement: () {
                      setState(() {
                        if (_selectedDailyLimit.hour > 0) {
                          _selectedDailyLimit = TimeOfDay(
                            hour: _selectedDailyLimit.hour - 1,
                            minute: _selectedDailyLimit.minute,
                          );
                        }
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTimePickerButton(
                    theme: theme,
                    colorScheme: colorScheme,
                    label: 'Minutos',
                    value: _selectedDailyLimit.minute,
                    onIncrement: () {
                      setState(() {
                        if (_selectedDailyLimit.minute < 55) {
                          _selectedDailyLimit = TimeOfDay(
                            hour: _selectedDailyLimit.hour,
                            minute: _selectedDailyLimit.minute + 5,
                          );
                        }
                      });
                    },
                    onDecrement: () {
                      setState(() {
                        if (_selectedDailyLimit.minute > 0) {
                          _selectedDailyLimit = TimeOfDay(
                            hour: _selectedDailyLimit.hour,
                            minute: _selectedDailyLimit.minute - 5,
                          );
                        }
                      });
                    },
                    step: 5,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimePickerButton({
    required ThemeData theme,
    required ColorScheme colorScheme,
    required String label,
    required int value,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
    int step = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: onDecrement,
              icon: Icon(
                Icons.remove_circle_outline,
                color: colorScheme.primary,
              ),
              iconSize: 28,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            Container(
              width: 40,
              alignment: Alignment.center,
              child: Text(
                value.toString().padLeft(2, '0'),
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontSize: AppTheme.textTitle,
                ),
              ),
            ),
            IconButton(
              onPressed: onIncrement,
              icon: Icon(Icons.add_circle_outline, color: colorScheme.primary),
              iconSize: 28,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTimeRangeCard(
    ThemeData theme,
    ColorScheme colorScheme,
    CustomColors customColors,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildTimeChip(
                  theme,
                  colorScheme,
                  'Inicio',
                  '${_selectedStartTime.hour.toString().padLeft(2, '0')}:${_selectedStartTime.minute.toString().padLeft(2, '0')}',
                  Icons.wb_sunny_outlined,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppTheme.baseRadius),
                  ),
                  child: Icon(
                    Icons.arrow_forward,
                    color: colorScheme.primary,
                    size: 18,
                  ),
                ),
                _buildTimeChip(
                  theme,
                  colorScheme,
                  'Fin',
                  '${_selectedEndTime.hour.toString().padLeft(2, '0')}:${_selectedEndTime.minute.toString().padLeft(2, '0')}',
                  Icons.nights_stay_outlined,
                ),
              ],
            ),
            const SizedBox(height: 20),
            RangeSlider(
              values: _activeHoursRange,
              min: 0,
              max: 24,
              divisions: 24,
              labels: RangeLabels(
                '${_activeHoursRange.start.round()}h',
                '${_activeHoursRange.end.round()}h',
              ),
              onChanged: (values) {
                setState(() {
                  _activeHoursRange = values;
                  _selectedStartTime = TimeOfDay(
                    hour: values.start.round(),
                    minute: 0,
                  );
                  _selectedEndTime = TimeOfDay(
                    hour: values.end.round(),
                    minute: 0,
                  );
                });
              },
              activeColor: colorScheme.primary,
              inactiveColor: colorScheme.outline,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeChip(
    ThemeData theme,
    ColorScheme colorScheme,
    String label,
    String time,
    IconData icon,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            shape: BoxShape.circle,
            border: Border.all(color: colorScheme.outline),
          ),
          child: Icon(icon, color: colorScheme.primary, size: 18),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
        const SizedBox(height: 4),
        Text(time, style: theme.textTheme.titleLarge),
      ],
    );
  }

  Widget _buildWeekDaysSelector(ThemeData theme, ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(7, (index) {
            final isSelected = _selectedDays.contains(index);
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isSelected) {
                    _selectedDays.remove(index);
                  } else {
                    _selectedDays.add(index);
                  }
                });
              },
              child: Container(
                width: (MediaQuery.of(context).size.width - 80) / 7,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? colorScheme.primary : colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppTheme.baseRadius),
                  border: Border.all(
                    color: isSelected
                        ? colorScheme.primary
                        : colorScheme.outline,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      _weekDays[index],
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isSelected
                            ? colorScheme.onPrimary
                            : colorScheme.onSurface,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _weekDaysFull[index].substring(0, 1),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: isSelected
                            ? colorScheme.onPrimary.withOpacity(0.8)
                            : colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildSpecialModesCard(ThemeData theme, ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSwitchTile(
              theme: theme,
              colorScheme: colorScheme,
              title: 'Modo noche',
              subtitle: 'Limita el uso antes de dormir',
              icon: Icons.bedtime_outlined,
              value: _enableBedtimeMode,
              onChanged: (value) => setState(() => _enableBedtimeMode = value),
            ),
            const Divider(color: Color(0xFF000000), height: 24),
            _buildSwitchTile(
              theme: theme,
              colorScheme: colorScheme,
              title: 'Modo escuela',
              subtitle: 'Restricciones en horario escolar',
              icon: Icons.school_outlined,
              value: _enableSchoolMode,
              onChanged: (value) => setState(() => _enableSchoolMode = value),
            ),
            const Divider(color: Color(0xFF000000), height: 24),
            _buildSwitchTile(
              theme: theme,
              colorScheme: colorScheme,
              title: 'Extensión fin de semana',
              subtitle: '+1 hora los sábados y domingos',
              icon: Icons.weekend_outlined,
              value: _enableWeekendExtension,
              onChanged: (value) =>
                  setState(() => _enableWeekendExtension = value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required ThemeData theme,
    required ColorScheme colorScheme,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppTheme.baseRadius),
          ),
          child: Icon(icon, color: colorScheme.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: colorScheme.primary,
        ),
      ],
    );
  }

  Widget _buildBreaksCard(ThemeData theme, ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildBreakSelector(
                    theme: theme,
                    colorScheme: colorScheme,
                    label: 'Cada',
                    value: _selectedBreakInterval,
                    unit: 'min',
                    onChanged: (value) =>
                        setState(() => _selectedBreakInterval = value),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildBreakSelector(
                    theme: theme,
                    colorScheme: colorScheme,
                    label: 'Descanso de',
                    value: _selectedBreakDuration,
                    unit: 'min',
                    onChanged: (value) =>
                        setState(() => _selectedBreakDuration = value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppTheme.baseRadius),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: colorScheme.primary,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Descanso de $_selectedBreakDuration minutos cada $_selectedBreakInterval minutos',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreakSelector({
    required ThemeData theme,
    required ColorScheme colorScheme,
    required String label,
    required int value,
    required String unit,
    required Function(int) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(AppTheme.baseRadius),
            border: Border.all(color: colorScheme.outline),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => onChanged(value > 15 ? value - 15 : 15),
                icon: Icon(Icons.remove, color: colorScheme.primary, size: 18),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              Text(
                '$value $unit',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                onPressed: () => onChanged(value < 120 ? value + 15 : 120),
                icon: Icon(Icons.add, color: colorScheme.primary, size: 18),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAppsConfigCard(ThemeData theme, ColorScheme colorScheme) {
    return GestureDetector(
      onTap: () => {Navigator.pushNamed(context, '/apps')},
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [colorScheme.secondary, colorScheme.primary],
                  ),
                  borderRadius: BorderRadius.circular(AppTheme.baseRadius),
                ),
                child: const Icon(
                  Icons.apps_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Configuración por app',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Personaliza límites para apps específicas',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.baseRadius),
                ),
                child: Icon(
                  Icons.arrow_forward_ios,
                  color: colorScheme.primary,
                  size: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton(ThemeData theme, ColorScheme colorScheme) {
    return SizedBox(
      width: double.infinity,
      child: AppButton(
        onPressed: _saveSettings,
        child: Text(
          'Guardar configuración',
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onPrimary,
          ),
        ),
      ),
    );
  }

  String _formatTimeLeft() {
    int hoursLeft = _selectedDailyLimit.hour - 1;
    int minutesLeft = _selectedDailyLimit.minute - 30;

    if (minutesLeft < 0) {
      minutesLeft += 60;
      hoursLeft -= 1;
    }

    if (hoursLeft < 0) hoursLeft = 0;
    if (minutesLeft < 0) minutesLeft = 0;

    return '${hoursLeft}h ${minutesLeft}min';
  }

  String _formatTimeUsed() {
    return '1h 30min';
  }

  void _saveSettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Configuración guardada correctamente'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.baseRadius),
        ),
      ),
    );
  }
}
