import 'package:flutter/material.dart';

import '../../models/modelsReportes/models_reportes.dart';

class DialogoConfirmarEliminarReporte {
  static Future<bool> mostrar(
    BuildContext context,
    ModelsReportes reporte,
  ) async {
    final respuesta = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          title: const Text('Eliminar reporte'),
          content: Text(
            '¿Seguro que deseas eliminar el reporte "${reporte.titulo}"? Esta acción no se puede deshacer.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancelar'),
            ),

            ElevatedButton.icon(
              icon: const Icon(Icons.delete_outlined),
              label: const Text('Eliminar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context, true);
              },
            ),
          ],
        );
      },
    );

    return respuesta ?? false;
  }
}