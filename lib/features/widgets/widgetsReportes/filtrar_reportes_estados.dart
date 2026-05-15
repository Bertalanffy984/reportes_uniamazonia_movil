import 'package:flutter/material.dart';

class FiltrarReportesEstados extends StatelessWidget {
  final String estadoSeleccionado;
  final void Function(String estado) onEstadoSeleccionado;

  const FiltrarReportesEstados({
    super.key,
    required this.estadoSeleccionado,
    required this.onEstadoSeleccionado,
  });

  static const List<String> estados = [
    'Todos',
    'Reportado',
    'En proceso',
    'Terminado',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: estados.map((estado) {
            final seleccionado = estadoSeleccionado == estado;

            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: ChoiceChip(
                label: Text(estado),
                selected: seleccionado,
                onSelected: (_) {
                  onEstadoSeleccionado(estado);
                },
                selectedColor: _colorEstado(estado),
                backgroundColor: Colors.grey.shade100,
                labelStyle: TextStyle(
                  color: seleccionado ? Colors.black87 : Colors.black54,
                  fontWeight: seleccionado ? FontWeight.w800 : FontWeight.w600,
                  fontSize: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: seleccionado
                        ? _colorBordeEstado(estado)
                        : Colors.grey.shade300,
                  ),
                ),
                elevation: seleccionado ? 2 : 0,
                pressElevation: 1,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  static Color _colorEstado(String estado) {
    final estadoNormalizado = estado.toLowerCase();

    if (estadoNormalizado == 'reportado') {
      return const Color(0xFFFFD75E);
    }

    if (estadoNormalizado == 'en proceso') {
      return const Color(0xFFFFA06A);
    }

    if (estadoNormalizado == 'terminado') {
      return const Color(0xFF8FE093);
    }

    return Colors.blue.shade50;
  }

  static Color _colorBordeEstado(String estado) {
    final estadoNormalizado = estado.toLowerCase();

    if (estadoNormalizado == 'reportado') {
      return const Color(0xFFE0B937);
    }

    if (estadoNormalizado == 'en proceso') {
      return const Color(0xFFD97946);
    }

    if (estadoNormalizado == 'terminado') {
      return const Color(0xFF5DBB63);
    }

    return Colors.blue.shade200;
  }
}