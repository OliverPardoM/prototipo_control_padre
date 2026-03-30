import 'package:control_parental/core/constants/avatar_constants.dart';
import 'package:control_parental/core/validators/child_validators.dart';
import 'package:control_parental/core/widgets/buttons/custom_button.dart';
import 'package:control_parental/core/widgets/inputs/custom_input.dart';
import 'package:control_parental/features/profile/domain/model/child_model.dart';
import 'package:control_parental/features/profile/ui/widgets/child_avatar.dart';
import 'package:flutter/material.dart';
import 'dart:math';

class ChildForm extends StatefulWidget {
  final Child? child;
  const ChildForm({super.key, this.child});

  @override
  State<ChildForm> createState() => _AddChildFormState();
}

class _AddChildFormState extends State<ChildForm> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final ageController = TextEditingController();
  int selectedAvatar = 0;
  bool _loading = false;

  String generateLinkCode() {
    final random = Random();

    const validCodes = [
      'PARENT-1234',
      'PARENT-5678',
      'PARENT-ABCD',
      'DEMO-0000',
    ];

    return validCodes[random.nextInt(validCodes.length)];
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
    });
    await Future.delayed(const Duration(seconds: 1)); // simulación API
    final linkCode = generateLinkCode();
    if (!mounted) return;
    setState(() {
      _loading = false;
    });
    Navigator.pop(context, {
      "name": nameController.text,
      "age": int.parse(ageController.text),
      "avatarIndex": selectedAvatar,
      "linkCode": linkCode,
    });
  }

  @override
  void initState() {
    super.initState();

    if (widget.child != null) {
      nameController.text = widget.child!.name;
      ageController.text = widget.child!.age.toString();
      selectedAvatar = widget.child!.avatarIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets;

    return Padding(
      padding: EdgeInsets.only(
        bottom: viewInsets.bottom,
        left: 16,
        right: 16,
        top: 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Añadir hijo", style: Theme.of(context).textTheme.titleLarge),

            const SizedBox(height: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Seleccionar avatar",
                  style: Theme.of(context).textTheme.titleMedium,
                ),

                const SizedBox(height: 12),

                SizedBox(
                  height: 70,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: AvatarConstants.avatars.length,
                    itemBuilder: (context, index) {
                      final isSelected = index == selectedAvatar;

                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: ChildAvatar(
                          size: 56,
                          icon: AvatarConstants.avatars[index],
                          selected: isSelected,
                          backgroundColor: Colors.grey.shade200,
                          iconColor: Colors.black54,
                          onTap: () {
                            setState(() {
                              selectedAvatar = index;
                            });
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            /// Nombre
            AppInput(
              label: "Nombre*",
              hintText: "Ingrese el nombre del hijo",
              prefixIcon: const Icon(Icons.child_care_outlined),
              controller: nameController,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: ChildValidators.validateName,
            ),

            const SizedBox(height: 16),

            /// Edad
            AppInput(
              label: "Edad*",
              hintText: "Ingrese la edad",
              prefixIcon: const Icon(Icons.cake_outlined),
              keyboardType: TextInputType.number,
              controller: ageController,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: ChildValidators.validateAge,
            ),

            const SizedBox(height: 24),

            AppButton(
              expanded: true,
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(widget.child == null ? "Guardar" : "Actualizar"),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
