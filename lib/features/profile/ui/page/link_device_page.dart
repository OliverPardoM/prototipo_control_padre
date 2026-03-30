import 'dart:async';
import 'package:control_parental/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class LinkDevicePage extends StatefulWidget {
  final String linkCode;

  const LinkDevicePage({super.key, required this.linkCode});

  @override
  State<LinkDevicePage> createState() => _LinkDevicePageState();
}

class _LinkDevicePageState extends State<LinkDevicePage> {
  Timer? _redirectTimer;

  @override
  void initState() {
    super.initState();

    // Espera a que el widget se monte para chequear si hay back
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final canPop = ModalRoute.of(context)?.canPop ?? false;

      if (!canPop) {
        // No hay back → esperar 1 minuto y redirigir
        _redirectTimer = Timer(const Duration(seconds: 7), () {
          Navigator.pushReplacementNamed(context, '/home');
        });
      }
    });
  }

  @override
  void dispose() {
    _redirectTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = Theme.of(context).extension<CustomColors>()!;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dispositivo de enlace"),
        automaticallyImplyLeading:
            ModalRoute.of(context)?.canPop ?? false, // muestra back solo si hay
      ),
      backgroundColor: customColors.background,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Utilice este código en el dispositivo de su hijo",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: QrImageView(
                data: widget.linkCode,
                version: QrVersions.auto,
                size: 220,
                backgroundColor: theme.colorScheme.surface,
                foregroundColor: customColors.foreground,
              ),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(width: 2, color: theme.colorScheme.primary),
              ),
              child: Text(
                widget.linkCode,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Introduzca este código en el teléfono del niño para vincular el dispositivo.",
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
