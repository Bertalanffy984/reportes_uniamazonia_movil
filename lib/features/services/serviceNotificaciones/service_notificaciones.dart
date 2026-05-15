import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../servicesGeneralsUser/servicesGeneralUser.dart';

final _supabase = Supabase.instance.client;

class ServiceNotificaciones {
  final String _tablaNotificaciones = 'Notificaciones';
  final String _tablaReportes = 'Reporte';

  Future<bool> crearNotificacionCambioEstado({
    required String reporteId,
    required String tituloReporte,
    required String nuevoEstado,
  }) async {
    try {
      final reporteIdLimpio = reporteId.trim();
      final tituloLimpio = tituloReporte.trim();
      final estadoLimpio = nuevoEstado.trim();

      if (reporteIdLimpio.isEmpty ||
          tituloLimpio.isEmpty ||
          estadoLimpio.isEmpty) {
        return false;
      }

      final mensaje =
          'Tu reporte titulado "$tituloLimpio" cambió a estado "$estadoLimpio".';

      await _supabase.from(_tablaNotificaciones).insert({
        'mensaje': mensaje,
        'estadoVista': false,
        'reporteId': reporteIdLimpio,
      });

      return true;
    } catch (e) {
      debugPrint('Error creando notificación: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> obtenerNotificacionesUsuarioActual() async {
    try {
      final reporteIds = await _obtenerReporteIdsUsuarioActual();

      if (reporteIds.isEmpty) {
        return [];
      }

      final respuesta = await _supabase
          .from(_tablaNotificaciones)
          .select('id, mensaje, estadoVista, enviadoEn, reporteId')
          .inFilter('reporteId', reporteIds)
          .order('enviadoEn', ascending: false);

      return List<Map<String, dynamic>>.from(respuesta);
    } catch (e) {
      debugPrint('Error obteniendo notificaciones: $e');
      return [];
    }
  }

  Future<int> contarNotificacionesNuevasUsuarioActual() async {
    try {
      final reporteIds = await _obtenerReporteIdsUsuarioActual();

      if (reporteIds.isEmpty) {
        return 0;
      }

      final respuesta = await _supabase
          .from(_tablaNotificaciones)
          .select('id')
          .inFilter('reporteId', reporteIds)
          .eq('estadoVista', false);

      return List<Map<String, dynamic>>.from(respuesta).length;
    } catch (e) {
      debugPrint('Error contando notificaciones nuevas: $e');
      return 0;
    }
  }

  Future<bool> marcarNotificacionesComoVistasUsuarioActual() async {
    try {
      final reporteIds = await _obtenerReporteIdsUsuarioActual();

      if (reporteIds.isEmpty) {
        return true;
      }

      await _supabase
          .from(_tablaNotificaciones)
          .update({'estadoVista': true})
          .inFilter('reporteId', reporteIds)
          .eq('estadoVista', false);

      return true;
    } catch (e) {
      debugPrint('Error marcando notificaciones como vistas: $e');
      return false;
    }
  }

  Future<List<String>> _obtenerReporteIdsUsuarioActual() async {
    final usuarioId = Servicesgneraluser().getIdUsuarioActual();

    if (usuarioId == null || usuarioId.trim().isEmpty) {
      return [];
    }

    final respuesta = await _supabase
        .from(_tablaReportes)
        .select('reporteId')
        .eq('usuarioId', usuarioId.trim());

    final datos = List<Map<String, dynamic>>.from(respuesta);

    return datos
        .map((reporte) => reporte['reporteId']?.toString() ?? '')
        .where((id) => id.trim().isNotEmpty)
        .toList();
  }
}
