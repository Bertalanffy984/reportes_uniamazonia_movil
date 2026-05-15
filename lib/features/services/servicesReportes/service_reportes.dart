import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/modelsReportes/models_reportes.dart';

final _supabase = Supabase.instance.client;

class ServiceReportes {
  final String _tablaReportes = 'Reporte';

  Future<bool> crearReporte(ModelsReportes reporte) async {
    try {
      await _supabase.from(_tablaReportes).insert(reporte.toJson());
      return true;
    } catch (e) {
      debugPrint('Error creando reporte: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> obtenerReportes() async {
    try {
      final respuesta = await _supabase
          .from(_tablaReportes)
          .select()
          .order('fechaCreacion', ascending: false);

      return List<Map<String, dynamic>>.from(respuesta);
    } catch (e) {
      debugPrint('Error obteniendo reportes: $e');
      return [];
    }
  }

  Future<List<ModelsReportes>> obtenerListaReportes() async {
    final datos = await obtenerReportes();

    return datos.map((reporte) {
      return ModelsReportes.fromJson(reporte);
    }).toList();
  }

  Future<bool> actualizarReporte(ModelsReportes reporte) async {
    try {
      final reporteId = reporte.reporteId?.trim() ?? '';
      final usuarioId = reporte.usuarioId?.trim() ?? '';

      if (reporteId.isEmpty) {
        debugPrint('No se puede actualizar: reporteId vacío');
        return false;
      }

      if (usuarioId.isEmpty) {
        debugPrint('No se puede actualizar: usuarioId vacío');
        return false;
      }

      final respuesta = await _supabase
          .from(_tablaReportes)
          .update({
            ...reporte.toJsonActualizar(),
            'imgUrl': reporte.imgUrl,
          })
          .eq('reporteId', reporteId)
          .eq('usuarioId', usuarioId)
          .select('reporteId');

      final filasActualizadas = List<Map<String, dynamic>>.from(respuesta);

      return filasActualizadas.isNotEmpty;
    } catch (e) {
      debugPrint('Error actualizando reporte: $e');
      return false;
    }
  }

  Future<bool> eliminarReporte(ModelsReportes reporte) async {
    try {
      final reporteId = reporte.reporteId?.trim() ?? '';
      final usuarioId = reporte.usuarioId?.trim() ?? '';

      if (reporteId.isEmpty) {
        debugPrint('No se puede eliminar: reporteId vacío');
        return false;
      }

      if (usuarioId.isEmpty) {
        debugPrint('No se puede eliminar: usuarioId vacío');
        return false;
      }

      final respuesta = await _supabase
          .from(_tablaReportes)
          .delete()
          .eq('reporteId', reporteId)
          .eq('usuarioId', usuarioId)
          .select('reporteId');

      final filasEliminadas = List<Map<String, dynamic>>.from(respuesta);

      return filasEliminadas.isNotEmpty;
    } catch (e) {
      debugPrint('Error eliminando reporte: $e');
      return false;
    }
  }

  Future<bool> actualizarEstadoReporte({
    required String reporteId,
    required String nuevoEstado,
  }) async {
    try {
      final idLimpio = reporteId.trim();
      final estadoLimpio = nuevoEstado.trim();

      if (idLimpio.isEmpty || estadoLimpio.isEmpty) {
        return false;
      }

      final respuesta = await _supabase
          .from(_tablaReportes)
          .update({'estado': estadoLimpio})
          .eq('reporteId', idLimpio)
          .select('reporteId, estado');

      final filasActualizadas = List<Map<String, dynamic>>.from(respuesta);

      return filasActualizadas.isNotEmpty;
    } catch (e) {
      debugPrint('Error actualizando estado del reporte: $e');
      return false;
    }
  }
}
