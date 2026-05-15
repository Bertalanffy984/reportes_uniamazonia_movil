import 'package:flutter/material.dart';

class IconoInteractivo extends StatefulWidget {
  final IconData icono;
  final Color color;
  final VoidCallback onTap;

  const IconoInteractivo({
    super.key,
    required this.icono,
    required this.color,
    required this.onTap,
  });

  @override
  State<IconoInteractivo> createState() => _IconoInteractivoState();
}

class _IconoInteractivoState extends State<IconoInteractivo> {
  double _scale = 1.0;

  void _animarClick() async {
    setState(() => _scale = 1.2); // agrandar un poco
    await Future.delayed(const Duration(milliseconds: 150));
    setState(() => _scale = 1.0); // volver al tamaño normal
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _scale,
      duration: const Duration(milliseconds: 150),
      child: IconButton(
        icon: Icon(widget.icono, color: widget.color),
        onPressed: _animarClick,
      ),
    );
  }
}
