import 'package:control_parental/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class AppsHeader extends StatelessWidget {
  const AppsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
        Expanded(
          child: Center(
            child: Text(
              "Apps",
              style: theme.textTheme.headlineLarge?.copyWith(
                fontSize: AppTheme.textHeadline,
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text("Hoy", style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
