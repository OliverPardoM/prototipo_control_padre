import 'package:control_parental/core/widgets/buttons/custom_button.dart';
import 'package:control_parental/core/widgets/inputs/app_password_input.dart';
import 'package:control_parental/core/widgets/inputs/custom_input.dart';
import 'package:control_parental/core/widgets/snackbar/snackbar_helper.dart';
import 'package:control_parental/features/auth/domain/provider/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<StatefulWidget> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> login() async {
    if (_formKey.currentState!.validate()) {
      final auth = context.read<AuthProvider>();

      final success = await auth.login(
        email: emailController.text,
        password: passwordController.text,
      );

      if (!mounted) return;

      if (success) {
        SnackbarHelper.showSuccess(
          context,
          message: "Inicio de sesión exitoso",
        );
        Navigator.pushNamed(context, '/setup-first-child');
      } else {
        SnackbarHelper.showError(
          context,
          message: "No se pudo iniciar sesión. Intenta nuevamente",
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    return Padding(
      padding: const EdgeInsets.all(24),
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
                "Inicio de sesión",
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 24),

              AppInput(
                label: "Usuario",
                hintText: "Ingresa tu usuario",
                controller: emailController,
                prefixIcon: const Icon(Icons.person),
              ),

              const SizedBox(height: 18),

              AppPasswordInput(controller: passwordController),

              const SizedBox(height: 28),

              AppButton(
                text: auth.isLoading ? "Iniciando..." : "Iniciar Sesión",
                expanded: true,
                onPressed: login,
              ),

              const SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("¿No tienes cuenta? "),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, '/register');
                    },
                    child: Text(
                      "Regístrate",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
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
    );
  }
}
