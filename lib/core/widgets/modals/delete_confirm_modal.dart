import 'package:control_parental/core/widgets/buttons/custom_button.dart';
import 'package:flutter/material.dart';

class DeleteConfirmDialog extends StatefulWidget {
  final String title;
  final String message;
  final Future<void> Function() onConfirm;

  const DeleteConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.onConfirm,
  });

  @override
  State<DeleteConfirmDialog> createState() => _DeleteConfirmDialogState();
}

class _DeleteConfirmDialogState extends State<DeleteConfirmDialog> {
  bool _loading = false;

  Future<void> _handleDelete() async {
    setState(() {
      _loading = true;
    });

    await widget.onConfirm();

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// icono
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.error.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.delete_outline,
                size: 32,
                color: Theme.of(context).colorScheme.error,
              ),
            ),

            const SizedBox(height: 16),

            Text(
              widget.title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 10),

            Text(
              widget.message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: "Cancelar",
                    variant: AppButtonVariant.outline,
                    onPressed: _loading
                        ? null
                        : () {
                            Navigator.pop(context);
                          },
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: AppButton(
                    variant: AppButtonVariant.destructive,
                    onPressed: _loading ? null : _handleDelete,
                    child: _loading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text("Eliminar"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
