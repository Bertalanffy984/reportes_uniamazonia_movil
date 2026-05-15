import 'package:flutter/material.dart';
import '../../services/serviceNotificaciones/service_notificaciones.dart';

class Notificaciones extends StatefulWidget {
  const Notificaciones({super.key});

  @override
  State<Notificaciones> createState() => _NotificacionesState();
}

class _NotificacionesState extends State<Notificaciones> {
  final ServiceNotificaciones _serviceNotificaciones = ServiceNotificaciones();

  int _cantidadNuevas = 0;
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    cargarCantidadNotificaciones();
  }

  Future<void> cargarCantidadNotificaciones() async {
    if (_cargando) return;

    try {
      _cargando = true;

      final cantidad = await _serviceNotificaciones
          .contarNotificacionesNuevasUsuarioActual();

      if (!mounted) return;

      setState(() {
        _cantidadNuevas = cantidad;
      });
    } catch (e) {
      debugPrint('Error cargando cantidad de notificaciones: $e');
    } finally {
      _cargando = false;
    }
  }

  Future<void> abrirPanelNotificaciones() async {
    await Navigator.pushNamed(context, '/notificaciones');

    await cargarCantidadNotificaciones();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: abrirPanelNotificaciones,
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            CircleAvatar(
              backgroundColor: Colors.blue.shade100,
              child: const Icon(
                Icons.notifications_outlined,
                color: Colors.black,
              ),
            ),

            if (_cantidadNuevas > 0)
              Positioned(
                top: -3,
                right: -3,
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 19,
                    minHeight: 19,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    _cantidadNuevas > 99 ? '99+' : '$_cantidadNuevas',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
