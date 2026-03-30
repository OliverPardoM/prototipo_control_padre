import 'package:control_parental/core/validators/auth_validators.dart';
import 'package:control_parental/core/widgets/buttons/custom_button.dart';
import 'package:control_parental/core/widgets/inputs/app_password_input.dart';
import 'package:control_parental/core/widgets/inputs/custom_input.dart';
import 'package:control_parental/core/widgets/snackbar/snackbar_helper.dart';
import 'package:control_parental/features/auth/domain/provider/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  State<RegisterForm> createState() => _RegisterForm();
}

class _RegisterForm extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _isFormValid = false;

  void _checkFormValid() {
    final isValid =
        AuthValidators.validateName(nameController.text) == null &&
        AuthValidators.validateEmail(emailController.text) == null &&
        AuthValidators.validatePassword(passwordController.text) == null &&
        AuthValidators.validateConfirmPassword(
              confirmPasswordController.text,
              passwordController.text,
            ) ==
            null;

    if (_isFormValid != isValid) {
      setState(() {
        _isFormValid = isValid;
      });
    }
  }

  Future<void> register() async {
    if (!_isFormValid) return;
    final auth = context.read<AuthProvider>();

    final success = await auth.register(
      name: nameController.text,
      email: emailController.text,
      password: passwordController.text,
    );
    if (success) {
      SnackbarHelper.showSuccess(
        context,
        message: "Cuenta creada correctamente ",
      );

      Navigator.pushNamed(context, '/login');
    } else {
      SnackbarHelper.showError(
        context,
        message: "No se pudo registrar. Intenta nuevamente",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Container(
            width: 380,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.08),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Crear cuenta",
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),

                  AppInput(
                    label: "Nombre",
                    hintText: "Ingresa tu nombre",
                    controller: nameController,
                    prefixIcon: const Icon(Icons.person_outline),
                    validator: AuthValidators.validateName,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    onChanged: (value) {
                      _checkFormValid(); // opcional: actualiza el estado del botón
                    },
                  ),
                  const SizedBox(height: 18),

                  AppInput(
                    label: "Correo",
                    hintText: "Ingresa tu correo",
                    controller: emailController,
                    prefixIcon: const Icon(Icons.email_outlined),
                    validator: AuthValidators.validateEmail,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    onChanged: (_) => _checkFormValid(),
                  ),
                  const SizedBox(height: 18),

                  AppPasswordInput(
                    label: "Contraseña",
                    controller: passwordController,
                    validator: AuthValidators.validatePassword,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    onChanged: (_) => _checkFormValid(),
                  ),
                  const SizedBox(height: 18),

                  AppPasswordInput(
                    label: "Confirmar contraseña",
                    controller: confirmPasswordController,
                    validator: (value) =>
                        AuthValidators.validateConfirmPassword(
                          value,
                          passwordController.text,
                        ),
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    onChanged: (_) => _checkFormValid(),
                  ),
                  const SizedBox(height: 28),

                  AppButton(
                    text: auth.isLoading ? "Creando cuenta..." : "Crear cuenta",
                    expanded: true,
                    onPressed: (_isFormValid && !auth.isLoading)
                        ? register
                        : null,
                  ),

                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("¿Ya tienes cuenta? "),
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, '/login'),
                        child: Text(
                          "Inicia sesión",
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
