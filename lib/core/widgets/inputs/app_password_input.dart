import 'package:control_parental/core/widgets/inputs/custom_input.dart';
import 'package:flutter/material.dart';

class AppPasswordInput extends StatefulWidget {
  final String? label;
  final String? hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autovalidateMode;
  const AppPasswordInput({
    super.key,
    this.label = "Contraseña",
    this.hintText = "Ingresa tu contraseña",
    this.controller,
    this.onChanged,
    this.validator,
    this.autovalidateMode,
  });

  @override
  State<AppPasswordInput> createState() => _AppPasswordInputState();
}

class _AppPasswordInputState extends State<AppPasswordInput> {
  bool obscure = true;

  @override
  Widget build(BuildContext context) {
    return AppInput(
      label: widget.label,
      hintText: widget.hintText,
      controller: widget.controller,
      onChanged: widget.onChanged,
      obscureText: obscure,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      prefixIcon: const Icon(Icons.lock_outline),
      suffixIcon: IconButton(
        icon: Icon(obscure ? Icons.visibility : Icons.visibility_off),
        onPressed: () {
          setState(() {
            obscure = !obscure;
          });
        },
      ),
    );
  }
}
