import 'package:control_parental/core/layout/page_with_tittle.dart';
import 'package:control_parental/core/theme/app_theme.dart';
import 'package:control_parental/features/configuration/ui/widgets/setting_card.dart';
import 'package:flutter/material.dart';

class ConfigurationPage extends StatelessWidget implements PageWithTitle {
  const ConfigurationPage({super.key});
  @override
  String get pageTitle => "Configuracion";
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = Theme.of(context).extension<CustomColors>()!;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: customColors.background,

        centerTitle: true,
        title: Text(
          "Configuración",
          style: theme.textTheme.headlineLarge?.copyWith(
            /* color: colorScheme.onPrimary, */
            fontSize: AppTheme.textHeadline,
          ),
        ),
      ),
      backgroundColor: customColors.background,
      body: Center(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SettingCard(
              icon: Icons.child_care,
              title: "Gestión de hijos",
              subtitle: "Administrar perfiles de tus hijos",
              onTap: () {
                Navigator.pushNamed(context, '/son-profile');
              },
            ),
            SettingCard(
              icon: Icons.account_circle,
              title: "Mi cuenta",
              subtitle: "Ver y editar tu perfil",
              onTap: () {
                Navigator.pushNamed(context, '/user-profile');
              },
            ),
          ],
        ),
      ),
    );
  }
}
