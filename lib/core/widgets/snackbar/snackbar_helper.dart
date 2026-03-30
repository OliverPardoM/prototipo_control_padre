import 'package:flutter/material.dart';

class SnackbarHelper {
  SnackbarHelper._();

  static void showSuccess(BuildContext context, {required String message}) {
    _show(
      context,
      message: message,
      backgroundColor: Theme.of(context).colorScheme.primary,
    );
  }

  static void showError(BuildContext context, {required String message}) {
    _show(context, message: message, backgroundColor: Colors.red);
  }

  static void showInfo(BuildContext context, {required String message}) {
    _show(context, message: message, backgroundColor: Colors.blue);
  }

  static void _show(
    BuildContext context, {
    required String message,
    required Color backgroundColor,
  }) {
    final messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
