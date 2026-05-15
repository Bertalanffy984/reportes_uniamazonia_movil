import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../utils/utilsEstadisticas/UtilsEstadisticas.dart';

class GraficoTortaEstado {
  Future<Map<String, int>> _obtenerDatosGrafico() async {
    final utils = Utilsestadisticas();
    await utils.cargarReportes();

    return utils.reportesPorEstado;
  }

  Widget graficoTortaEstados() {
    return FutureBuilder<Map<String, int>>(
      future: _obtenerDatosGrafico(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _contenedorBase(
            child: const SizedBox(
              height: 280,
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        if (snapshot.hasError) {
          return _contenedorBase(
            child: const SizedBox(
              height: 220,
              child: Center(
                child: Text(
                  'Error al cargar las estadísticas',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ),
          );
        }

        final datos = snapshot.data ?? {};

        final reportado = datos['Reportado'] ?? 0;
        final enProceso = datos['En proceso'] ?? 0;
        final terminado = datos['Terminado'] ?? 0;

        final total = reportado + enProceso + terminado;

        if (total == 0) {
          return _contenedorBase(
            child: const SizedBox(
              height: 220,
              child: Center(
                child: Text(
                  'No hay datos por estado para mostrar',
                  style: TextStyle(color: Colors.black54),
                ),
              ),
            ),
          );
        }

        return _construirGrafico(
          reportado: reportado,
          enProceso: enProceso,
          terminado: terminado,
        );
      },
    );
  }

  Widget _construirGrafico({
    required int reportado,
    required int enProceso,
    required int terminado,
  }) {
    return _contenedorBase(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Incidencias por estado',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF343A4A),
            ),
          ),

          const SizedBox(height: 4),

          const Text(
            'Número de incidencias por cada tipo',
            style: TextStyle(fontSize: 13, color: Color(0xFF5F6575)),
          ),

          const SizedBox(height: 22),

          SizedBox(
            height: 230,
            child: PieChart(
              PieChartData(
                sectionsSpace: 0,
                centerSpaceRadius: 0,
                sections: [
                  PieChartSectionData(
                    value: reportado.toDouble(),
                    color: const Color.fromARGB(255, 241, 123, 11),
                    title: '',
                    radius: 105,
                  ),
                  PieChartSectionData(
                    value: enProceso.toDouble(),
                    color: const Color.fromARGB(255, 228, 33, 33),
                    title: '',
                    radius: 105,
                  ),
                  PieChartSectionData(
                    value: terminado.toDouble(),
                    color: const Color.fromARGB(255, 17, 207, 45),
                    title: '',
                    radius: 105,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          _itemLeyenda(
            color: const Color(0xFFFF9F1C),
            texto: 'Reportado',
            valor: reportado,
          ),

          const SizedBox(height: 12),

          _itemLeyenda(
            color: const Color.fromARGB(255, 248, 96, 96),
            texto: 'En proceso',
            valor: enProceso,
          ),

          const SizedBox(height: 12),

          _itemLeyenda(
            color: const Color(0xFF4CAF5B),
            texto: 'Terminado',
            valor: terminado,
          ),
        ],
      ),
    );
  }

  Widget _contenedorBase({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF9FF),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _itemLeyenda({
    required Color color,
    required String texto,
    required int valor,
  }) {
    return Row(
      children: [
        Container(
          width: 13,
          height: 13,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            texto,
            style: const TextStyle(fontSize: 15, color: Color(0xFF5F6575)),
          ),
        ),

        Text(
          valor.toString(),
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Color(0xFF343A4A),
          ),
        ),
      ],
    );
  }
}
