import 'package:control_parental/features/auth/ui/widgets/diagonal_clipper.dart';
import 'package:control_parental/features/auth/ui/widgets/register_form.dart';
import 'package:flutter/material.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Stack(
        children: [
          Container(color: theme.colorScheme.background),
          Align(
            alignment: Alignment.bottomCenter,
            child: ClipPath(
              clipper: DiagonalClipper(),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.60,
                color: theme.colorScheme.primary,
              ),
            ),
          ),

          const Center(child: RegisterForm()),
        ],
      ),
    );
  }
}
