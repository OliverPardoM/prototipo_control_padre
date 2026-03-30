import 'package:control_parental/core/theme/app_theme.dart';
import 'package:control_parental/core/widgets/modals/delete_confirm_modal.dart';
import 'package:control_parental/core/widgets/snackbar/snackbar_helper.dart';
import 'package:control_parental/features/profile/domain/provider/child_provider.dart';
import 'package:control_parental/features/profile/domain/model/child_model.dart';
import 'package:control_parental/features/profile/ui/widgets/add_child_card.dart';
import 'package:control_parental/features/profile/ui/widgets/childrem_form.dart';
import 'package:control_parental/features/profile/ui/widgets/child_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfileSonPage extends StatelessWidget {
  const ProfileSonPage({super.key});

  Future<void> _addChild(BuildContext context) async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const ChildForm(),
    );

    if (result != null && context.mounted) {
      final provider = context.read<ChildProvider>();
      final linkCode = result["linkCode"];

      // Agregar el hijo
      provider.addChild(
        name: result["name"],
        age: result["age"],
        avatarIndex: result["avatarIndex"],
        linkCode: linkCode,
        deviceName: "SM-G781B",
      );

      // Selecciona automáticamente el nuevo hijo
      final newChild = provider.children.last;
      provider.selectChild(newChild);
      SnackbarHelper.showSuccess(
        context,
        message: "Hijo agregado correctamente",
      );

      if (context.mounted) {
        Navigator.pushNamed(context, '/link-device', arguments: linkCode);
      }
    }
  }

  Future<void> _editChild(Child child, BuildContext context) async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => ChildForm(child: child),
    );

    if (result != null) {
      final provider = context.read<ChildProvider>();
      provider.editChild(
        child,
        name: result["name"],
        age: result["age"],
        avatarIndex: result["avatarIndex"],
      );
      SnackbarHelper.showSuccess(context, message: "Perfil actualizado");
    }
  }

  void _deleteChild(BuildContext context, Child child) {
    showDialog(
      context: context,
      builder: (_) => DeleteConfirmDialog(
        title: "Eliminar hijo",
        message: "¿Seguro que deseas eliminar el perfil de ${child.name}?",
        onConfirm: () async {
          await Future.delayed(const Duration(seconds: 1)); // simula API
          final provider = context.read<ChildProvider>();
          provider.removeChild(child);

          if (context.mounted) {
            SnackbarHelper.showSuccess(
              context,
              message: "Hijo eliminado correctamente",
            );
          }
          if (provider.selectedChild == null) {
            Navigator.pushReplacementNamed(context, "/setup-first-child");
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = Theme.of(context).extension<CustomColors>()!;
    final provider = context.watch<ChildProvider>();
    final selectedChild = provider.selectedChild;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: customColors.background,

        centerTitle: true,
        title: Text(
          "Hijos",
          style: theme.textTheme.headlineLarge?.copyWith(
            fontSize: AppTheme.textHeadline,
          ),
        ),

        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: customColors.foreground),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      backgroundColor: customColors.background,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...provider.children.map(
            (child) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GestureDetector(
                onTap: () {
                  provider.selectChild(child);
                },
                child: ChildCard(
                  child: child,
                  onEdit: () => _editChild(child, context),
                  onDelete: () => _deleteChild(context, child),
                  isSelected: selectedChild == child,
                ),
              ),
            ),
          ),

          AddChildCard(onTap: () => _addChild(context)),
        ],
      ),
    );
  }
}
