import 'package:control_parental/core/theme/app_theme.dart';
import 'package:control_parental/features/time/domain/models/app_model.dart';
import 'package:control_parental/features/time/ui/widgets/app_header.dart';
import 'package:control_parental/features/time/ui/widgets/app_item_lite.dart';
import 'package:control_parental/features/time/ui/widgets/buscador.dart';
import 'package:flutter/material.dart';

class AppsPage extends StatelessWidget {
  const AppsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = Theme.of(context).extension<CustomColors>()!;
    final apps = [
      AppModel(
        name: "Google",
        icon: "assets/icons/google.png",
        age: "3+",
        usage: "0 min",
      ),
      AppModel(
        name: "Instagram",
        icon: "assets/icons/instagram.png",
        age: "3+",
        usage: "0 min",
      ),
      AppModel(
        name: "Whatsapp",
        icon: "assets/icons/whatsapp.png",
        age: "3+",
        usage: "0 min",
      ),
      AppModel(
        name: "TikTok",
        icon: "assets/icons/tiktok.png",
        age: "3+",
        usage: "0 min",
      ),
      AppModel(
        name: "Instagram",
        icon: "assets/icons/instagram.png",
        age: "3+",
        usage: "0 min",
      ),
      AppModel(
        name: "Whatsapp",
        icon: "assets/icons/whatsapp.png",
        age: "3+",
        usage: "0 min",
      ),
      AppModel(
        name: "TikTok",
        icon: "assets/icons/tiktok.png",
        age: "3+",
        usage: "0 min",
      ),
      AppModel(
        name: "Instagram",
        icon: "assets/icons/instagram.png",
        age: "3+",
        usage: "0 min",
      ),
      AppModel(
        name: "Whatsapp",
        icon: "assets/icons/whatsapp.png",
        age: "3+",
        usage: "0 min",
      ),
      AppModel(
        name: "TikTok",
        icon: "assets/icons/tiktok.png",
        age: "3+",
        usage: "0 min",
      ),
    ];

    return Scaffold(
      backgroundColor: customColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const AppsHeader(),

              const SizedBox(height: 16),

              AppsSearchAndFilter(
                onChanged: (search, filter) {
                  print("Buscar: $search");
                  print("Filtro: $filter");
                },
              ),

              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text("Aplicaciones", style: TextStyle(color: Colors.grey)),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: apps.length,
                  itemBuilder: (_, i) {
                    return AppItemTile(app: apps[i]);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
