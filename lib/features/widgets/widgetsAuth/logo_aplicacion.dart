import 'package:flutter/material.dart';

class LogoAutenticacion extends StatelessWidget {
  final double altura;
  final double ancho;
  final int padding;
  const LogoAutenticacion({
    super.key,
    required this.altura,
    required this.ancho,
    required this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Padding(
      padding: const EdgeInsets.all(40),
      child: SizedBox(
        height: size.height * altura,
        width: size.width * ancho,
        child: Image.asset(
          "assets/images/icono_sitio.png",
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
