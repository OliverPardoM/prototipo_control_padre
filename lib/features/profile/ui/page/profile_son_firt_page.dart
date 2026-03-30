import 'package:control_parental/core/widgets/buttons/custom_button.dart';
import 'package:control_parental/features/profile/domain/provider/child_provider.dart';
import 'package:flutter/material.dart';
import 'package:control_parental/core/theme/app_theme.dart';
import 'package:control_parental/features/profile/ui/widgets/childrem_form.dart';
import 'package:provider/provider.dart';

class FirstChildSetupPage extends StatelessWidget {
  const FirstChildSetupPage({super.key});

  Future<void> _addFirstChild(BuildContext context) async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const ChildForm(),
    );

    if (result != null) {
      final provider = context.read<ChildProvider>();
      provider.addChild(
        name: result["name"],
        age: result["age"],
        avatarIndex: result["avatarIndex"],
        linkCode: result["linkCode"],
        deviceName: "SM-G781B",
      );

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/link-device',
        (route) => false,
        arguments: result["linkCode"],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<CustomColors>()!;

    return Scaffold(
      backgroundColor: customColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.child_care, size: 100),
              const SizedBox(height: 30),
              const Text(
                "Agrega el primer perfil de tu hijo",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                "Para comenzar a monitorear el uso del dispositivo, primero debes crear el perfil de tu hijo.",
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              AppButton(
                expanded: true,
                onPressed: () => _addFirstChild(context),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.add),
                    SizedBox(width: 8),
                    Text("Agregar hijo"),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Podrás agregar más hijos después.",
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
