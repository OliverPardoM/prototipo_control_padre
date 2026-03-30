// lib/features/time/ui/widgets/app_config_modal.dart

import 'package:control_parental/core/theme/app_theme.dart';
import 'package:control_parental/core/widgets/buttons/custom_button.dart';
import 'package:control_parental/core/widgets/snackbar/snackbar_helper.dart';
import 'package:control_parental/features/time/domain/service/app_config_service.dart';
import 'package:flutter/material.dart';
import 'package:control_parental/features/time/domain/models/app_model.dart';
import 'package:control_parental/features/time/domain/models/app_config_model.dart';

class AppConfigSheet extends StatefulWidget {
  final AppModel app;
  final Function(AppConfigModel)? onConfigSaved;

  const AppConfigSheet({super.key, required this.app, this.onConfigSaved});

  @override
  State<AppConfigSheet> createState() => _AppConfigSheetState();
}

class _AppConfigSheetState extends State<AppConfigSheet> {
  AppAccessType? _selectedOption;
  bool _showTimeConfig = false;

  late FixedExtentScrollController _hoursController;
  late FixedExtentScrollController _minutesController;

  int _selectedHours = 0;
  int _selectedMinutes = 0;

  final AppConfigRepository _repository = AppConfigRepository();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _hoursController = FixedExtentScrollController();
    _minutesController = FixedExtentScrollController();
    _loadExistingConfig();
  }

  @override
  void dispose() {
    _hoursController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  Future<void> _loadExistingConfig() async {
    setState(() => _isLoading = true);
    try {
      final existingConfig = await _repository.getAppConfiguration(
        widget.app.name,
      );
      if (existingConfig != null) {
        setState(() {
          _selectedOption = existingConfig.accessType;
          if (existingConfig.timeLimit != null) {
            _selectedHours = existingConfig.timeLimit!.inHours;
            _selectedMinutes = existingConfig.timeLimit!.inMinutes.remainder(
              60,
            );

            // Animar los controladores a los valores guardados
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _hoursController.jumpToItem(_selectedHours);
              _minutesController.jumpToItem(
                _selectedMinutes ~/ 5,
              ); // Porque los minutos van de 5 en 5
            });
          }
          if (existingConfig.accessType == AppAccessType.timeLimit) {
            _showTimeConfig = true;
          }
        });
      }
    } catch (e) {
      print('Error loading config: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveConfiguration() async {
    if (_selectedOption == null) return;

    setState(() => _isLoading = true);

    final config = AppConfigModel(
      appName: widget.app.name,
      accessType: _selectedOption!,
      timeLimit: _selectedOption == AppAccessType.timeLimit
          ? Duration(hours: _selectedHours, minutes: _selectedMinutes)
          : null,
    );

    try {
      await _repository.saveAppConfiguration(config);

      if (widget.onConfigSaved != null) {
        widget.onConfigSaved!(config);
      }

      if (mounted) {
        SnackbarHelper.showSuccess(
          context,
          message: "Configuración guardada para ${widget.app.name}",
        );
        Navigator.pop(context, config);
      }
    } catch (e) {
      if (mounted) {
        SnackbarHelper.showError(context, message: "Error al guardar: $e");
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _handleOptionSelection(AppAccessType option) {
    setState(() {
      _selectedOption = option;
      if (option == AppAccessType.timeLimit) {
        _showTimeConfig = true;
      } else {
        _saveConfiguration();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = Theme.of(context).extension<CustomColors>()!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// handle
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: customColors.background,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),

                /// icon
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(widget.app.icon, width: 70, height: 70),
                ),

                const SizedBox(height: 12),

                Text(
                  widget.app.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                if (!_showTimeConfig) ...[
                  const Text(
                    "Cambiar estado:",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                  ),

                  const SizedBox(height: 16),

                  _buildOptionTile(
                    context,
                    title: "Siempre disponible",
                    option: AppAccessType.alwaysAvailable,
                    icon: Icons.check_circle_outline,
                    iconColor: Colors.green,
                    description: "App siempre disponible sin restricciones",
                  ),

                  _buildOptionTile(
                    context,
                    title: "Siempre bloqueado",
                    option: AppAccessType.alwaysBlocked,
                    icon: Icons.block_outlined,
                    iconColor: Colors.red,
                    description: "App bloqueada permanentemente",
                  ),

                  _buildOptionTile(
                    context,
                    title: "Establecer un límite",
                    option: AppAccessType.timeLimit,
                    icon: Icons.timer_outlined,
                    iconColor: Colors.blue,
                    description: "Establecer límite de tiempo diario",
                  ),
                ] else ...[
                  /// selector tiempo scrollable
                  const Text(
                    "¿Cuánto tiempo por día puede usar esta app?",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),

                  const SizedBox(height: 30),

                  _buildScrollableTimePicker(context),

                  const SizedBox(height: 30),

                  Row(
                    children: [
                      /*   Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _showTimeConfig = false;
                              _selectedOption = null;
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text("Cancelar"),
                        ),
                      ), */
                      Expanded(
                        child: AppButton(
                          variant: AppButtonVariant.outline,
                          onPressed: () {
                            setState(() {
                              _showTimeConfig = false;
                              _selectedOption = null;
                            });
                          },

                          child: const Text("Cancelar"),
                        ),
                      ),
                      const SizedBox(width: 12),
                      /*     Expanded(
                        child: ElevatedButton(
                          onPressed: _saveConfiguration,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text("Guardar"),
                        ),
                      ), */
                      Expanded(
                        child: AppButton(
                          onPressed: _saveConfiguration,
                          child: const Text("Guardar"),
                        ),
                      ),
                    ],
                  ),
                ],

                if (!_showTimeConfig) ...[
                  const SizedBox(height: 20),

                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Close"),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _buildOptionTile(
    BuildContext context, {
    required String title,
    required AppAccessType option,
    required IconData icon,
    required Color iconColor,
    String? description,
  }) {
    final isSelected = _selectedOption == option;
    final theme = Theme.of(context);
    final customColors = Theme.of(context).extension<CustomColors>()!;
    return GestureDetector(
      onTap: () => _handleOptionSelection(option),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? customColors.background.withOpacity(0.5)
              : customColors.background,
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? Border.all(
                  color: isSelected ? iconColor : Colors.grey.shade200,
                  width: 1.5,
                )
              : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected ? iconColor : null,
                    ),
                  ),
                  if (description != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: iconColor, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildScrollableTimePicker(BuildContext context) {
    return Container(
      height: 150,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              // Selector de horas
              Expanded(
                child: _buildWheelSelector(
                  controller: _hoursController,
                  value: _selectedHours,
                  range: List.generate(24, (index) => index),
                  label: "Horas",
                  onValueChanged: (value) {
                    setState(() {
                      _selectedHours = value;
                    });
                  },
                ),
              ),

              const Text(
                ":",
                style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
              ),

              // Selector de minutos (de 5 en 5)
              Expanded(
                child: _buildWheelSelector(
                  controller: _minutesController,
                  value: _selectedMinutes,
                  range: List.generate(
                    12,
                    (index) => index * 5,
                  ), // 0, 5, 10, ..., 55
                  label: "Minutos",
                  onValueChanged: (value) {
                    setState(() {
                      _selectedMinutes = value;
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWheelSelector({
    required FixedExtentScrollController controller,
    required int value,
    required List<int> range,
    required String label,
    required Function(int) onValueChanged,
  }) {
    final theme = Theme.of(context);
    final customColors = Theme.of(context).extension<CustomColors>()!;
    return Column(
      children: [
        Text(label, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 8),
        Expanded(
          child: Stack(
            children: [
              // Efecto de fondo para el selector
              Container(
                decoration: BoxDecoration(
                  color: customColors.background,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),

              // ListView circular
              ListWheelScrollView.useDelegate(
                controller: controller,
                itemExtent: 50,
                diameterRatio: 1.5,
                perspective: 0.005,
                physics: const FixedExtentScrollPhysics(),
                onSelectedItemChanged: (index) {
                  onValueChanged(range[index]);
                },
                childDelegate: ListWheelChildBuilderDelegate(
                  childCount: range.length,
                  builder: (context, index) {
                    final isSelected = range[index] == value;
                    return Center(
                      child: Text(
                        range[index].toString().padLeft(2, '0'),
                        style: TextStyle(
                          fontSize: isSelected ? 28 : 20,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected
                              ? Colors.blue
                              : Colors.grey.shade600,
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Efecto de resaltado para el item seleccionado
              /* Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: Colors.blue.withOpacity(0.3),
                          width: 1,
                        ),
                        bottom: BorderSide(
                          color: Colors.blue.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ), */
            ],
          ),
        ),
      ],
    );
  }
}
