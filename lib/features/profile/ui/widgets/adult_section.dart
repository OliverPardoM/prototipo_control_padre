import 'package:flutter/material.dart';

class AdultsSection extends StatelessWidget {
  const AdultsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Adults", style: theme.textTheme.titleLarge),

          const SizedBox(height: 4),

          const Text(
            "Add family members to manage your kids' devices together",
          ),

          const SizedBox(height: 16),

          Row(
            children: const [
              CircleAvatar(child: Icon(Icons.phone_android)),

              SizedBox(width: 12),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "SM-G781B",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),

                  Text("You"),
                ],
              ),
            ],
          ),

          const Divider(height: 32),

          Row(
            children: [
              const CircleAvatar(child: Icon(Icons.add)),

              const SizedBox(width: 12),

              Text(
                "Add an adult",
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
