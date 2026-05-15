import 'package:flutter/cupertino.dart';

import '../pages/InicioSesion/inicio_sesion.dart';
import '../pages/bienvenida/bienvenida.dart';
import '../pages/creacionReportes/creacion_reportes.dart';
import '../pages/estadisticas/estadisticas.dart';
import '../pages/gestionUsuario/gestion_usuario.dart';
import '../pages/notificaciones/notificaciones.dart';
import '../pages/registroUsuarios/registro_usuarios.dart';
import '../pages/reportes/reportes.dart';

class RouteGenerals {
  static const inicioSesion = '/';
  static const registroUsuario = '/registro_usuario';
  static const bienvenida = '/bienvenida';
  static const reportes = '/reportes';
  static const crearReporte = '/crear_reporte';
  static const gestionUsuario = '/gestion_usuario';
  static const notificaciones = '/notificaciones';
  static const estadisticas = '/estadisticas';

  static Map<String, WidgetBuilder> get routes => {
        inicioSesion: (context) => const InicioSesion(),
        registroUsuario: (context) => const RegistroUsuarios(),
        bienvenida: (context) => const Bienvenida(),
        reportes: (context) => const Reportes(),
        crearReporte: (context) => const CreacionReportes(),
        gestionUsuario: (context) => const GestionUsuario(),
        estadisticas: (context) => const Estadisticas(),
        notificaciones: (context) => const NotificacionesPage(),
      };
}
