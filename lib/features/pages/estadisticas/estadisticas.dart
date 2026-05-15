import 'package:flutter/material.dart';
import '../../widgets/widgetsGenerales/contenido_app_bar.dart';
import '../../widgets/widgetsEstadisticas/grafico_barras.dart';
import '../../widgets/widgetsEstadisticas/grafico_torta_estado.dart';
import '../../widgets/widgetsEstadisticas/tarjeta_total_reportes.dart';
import '../../widgets/widgetsGenerales/barra_inferior_navegacion.dart';
import '../../widgets/widgetsNotificaciones/notificaciones.dart';

class Estadisticas extends StatefulWidget {
  const Estadisticas({super.key});

  @override
  State<Estadisticas> createState() => _EstadisticasState();
}

class _EstadisticasState extends State<Estadisticas> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [ContenidoAppBar()]),
        actions: const [Notificaciones()],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 30),
          child: Column(spacing: 10, children: listaGraficos),
        ),
      ),
      bottomNavigationBar: BarraInferiorNavegacion(indiceInicial: 2),
    );
  }

  List<Widget> listaGraficos = [
    TarjetaTotalReportes().tarjetaTotalReportes(),
    GraficoBarras().graficoBarrasIncidencias(),
    GraficoTortaEstado().graficoTortaEstados(),
  ];
}
