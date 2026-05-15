import 'package:flutter/material.dart';

class BarraInferiorNavegacion extends StatefulWidget {
  final int indiceInicial;

  const BarraInferiorNavegacion({
    super.key,
    this.indiceInicial = 0,
  });

  @override
  State<BarraInferiorNavegacion> createState() =>
      _BarraInferiorNavegacionState();
}

class _BarraInferiorNavegacionState extends State<BarraInferiorNavegacion> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.indiceInicial;
  }

  void _cambiarIndice(int indice) {
    if (indice == _selectedIndex) return;

    setState(() => _selectedIndex = indice);

    switch (indice) {
      case 0:
        Navigator.pushReplacementNamed(context, '/bienvenida');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/reportes');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/estadisticas');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/crear_reporte');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: _cambiarIndice,
      selectedItemColor: Colors.blue,
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
        BottomNavigationBarItem(
          icon: Icon(Icons.assignment),
          label: 'Reportes',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart),
          label: 'Estadísticas',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.add),
          label: 'Crear reporte',
        ),
      ],
    );
  }
}
