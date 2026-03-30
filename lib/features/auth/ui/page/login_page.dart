import 'package:control_parental/core/theme/app_theme.dart';
import 'package:control_parental/features/auth/ui/widgets/diagonal_clipper.dart';
import 'package:control_parental/features/auth/ui/widgets/login_form.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = Theme.of(context).extension<CustomColors>()!;
    return Scaffold(
      body: Stack(
        children: [
          Container(color: customColors.background),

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

          const Center(child: LoginForm()),
        ],
      ),
    );
  }
}
