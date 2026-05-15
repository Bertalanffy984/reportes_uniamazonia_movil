import 'package:flutter/material.dart';

class TextoEnlaces extends StatelessWidget {
  final String contenido;
  final Alignment alineacion;
  final String rutaPagina;

  const TextoEnlaces({
    super.key,
    required this.contenido,
    required this.alineacion,
    required this.rutaPagina,
  });

  @override
  Widget build(BuildContext context) {
    final tieneRuta = rutaPagina.trim().isNotEmpty;

    return Align(
      alignment: alineacion,
      child: InkWell(
        onTap: tieneRuta
            ? () {
                Navigator.pushNamed(context, rutaPagina);
              }
            : null,
        child: Text(
          contenido,
          style: TextStyle(
            color: tieneRuta ? Colors.blue : Colors.grey,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
