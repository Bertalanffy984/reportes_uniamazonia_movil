import 'package:flutter/material.dart';

class MensajeScaffold {
  MensajeScaffold._();

  static void mostrarMensaje(
    BuildContext context,
    String mensaje, {
    Duration duration = const Duration(seconds: 3),
    SnackBarBehavior behavior = SnackBarBehavior.floating,
  }) {
    if (!context.mounted) return;

    final scaffoldMessenger = ScaffoldMessenger.maybeOf(context);

    if (scaffoldMessenger == null) {
      return;
    }

    scaffoldMessenger.clearSnackBars();
    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text(mensaje),
        behavior: behavior,
        duration: duration,
      ),
    );
  }
}
