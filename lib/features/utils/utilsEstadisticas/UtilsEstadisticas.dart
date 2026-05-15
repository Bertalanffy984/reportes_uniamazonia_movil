// ignore_for_file: file_names
import '../../models/modelsReportes/models_reportes.dart';
import '../../services/servicesReportes/service_reportes.dart';

class Utilsestadisticas {
  List<ModelsReportes> _reportes = [];

  Future<void> cargarReportes() async {
    _reportes = await ServiceReportes().obtenerListaReportes();
  }

  int obtenerTotalReportes() => _reportes.length;

  Map<String, int> get reportesPorTipo {
    final Map<String, int> resultado = {};

    for (final reporte in _reportes) {
      final tipo = reporte.tipoInsidente.trim().isEmpty
          ? 'Sin tipo'
          : reporte.tipoInsidente.trim();

      resultado[tipo] = (resultado[tipo] ?? 0) + 1;
    }

    return resultado;
  }

  Map<String, int> get reportesPorEstado {
    final Map<String, int> resultado = {};

    for (final reporte in _reportes) {
      final estado = reporte.estado?.trim().isEmpty ?? true
          ? 'Reportado'
          : reporte.estado!.trim();

      resultado[estado] = (resultado[estado] ?? 0) + 1;
    }

    return resultado;
  }
}
