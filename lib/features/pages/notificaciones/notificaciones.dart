import 'package:flutter/material.dart';

import '../../services/serviceNotificaciones/service_notificaciones.dart';

class NotificacionesPage extends StatefulWidget {
  const NotificacionesPage({super.key});

  @override
  State<NotificacionesPage> createState() => _NotificacionesPageState();
}

class _NotificacionesPageState extends State<NotificacionesPage> {
  final ServiceNotificaciones _serviceNotificaciones = ServiceNotificaciones();

  bool _cargando = true;
  List<Map<String, dynamic>> _notificaciones = [];

  @override
  void initState() {
    super.initState();
    cargarNotificaciones();
  }

  Future<void> cargarNotificaciones() async {
    try {
      setState(() {
        _cargando = true;
      });

      final datos =
          await _serviceNotificaciones.obtenerNotificacionesUsuarioActual();

      await _serviceNotificaciones.marcarNotificacionesComoVistasUsuarioActual();

      if (!mounted) return;

      setState(() {
        _notificaciones = datos;
        _cargando = false;
      });
    } catch (e) {
      debugPrint('Error cargando notificaciones: $e');

      if (!mounted) return;

      setState(() {
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const Text('Notificaciones'),
      ),
      body: SafeArea(
        child: _cargando
            ? const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : _contenido(),
      ),
    );
  }

  Widget _contenido() {
    if (_notificaciones.isEmpty) {
      return _estadoVacio();
    }

    return RefreshIndicator(
      onRefresh: cargarNotificaciones,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _notificaciones.length,
        itemBuilder: (context, index) {
          final notificacion = _notificaciones[index];

          return _tarjetaNotificacion(notificacion);
        },
      ),
    );
  }

  Widget _estadoVacio() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.notifications_none_outlined,
              size: 72,
              color: Colors.blueGrey.shade300,
            ),
            const SizedBox(height: 16),
            const Text(
              'No tienes notificaciones',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Cuando el estado de uno de tus reportes cambie, aparecerá aquí.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tarjetaNotificacion(Map<String, dynamic> notificacion) {
    final mensaje = notificacion['mensaje']?.toString() ?? '';
    final enviadoEn = notificacion['enviadoEn'];
    final estadoVista = notificacion['estadoVista'] == true;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: estadoVista ? Colors.white : const Color(0xFFEAF3FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: estadoVista ? Colors.grey.shade200 : Colors.blue.shade100,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.045),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: estadoVista ? Colors.grey.shade100 : Colors.blue.shade100,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.notifications_active_outlined,
            color: estadoVista ? Colors.black54 : Colors.blue.shade700,
          ),
        ),
        title: Text(
          mensaje,
          style: TextStyle(
            fontSize: 14,
            fontWeight: estadoVista ? FontWeight.w500 : FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            children: [
              const Icon(
                Icons.schedule,
                size: 14,
                color: Colors.black45,
              ),
              const SizedBox(width: 4),
              Text(
                _formatearFecha(enviadoEn),
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatearFecha(dynamic valor) {
    if (valor == null) {
      return 'Sin fecha';
    }

    final fecha = DateTime.tryParse(valor.toString());

    if (fecha == null) {
      return valor.toString();
    }

    final fechaLocal = fecha.toLocal();

    final dia = fechaLocal.day.toString().padLeft(2, '0');
    final mes = fechaLocal.month.toString().padLeft(2, '0');
    final anio = fechaLocal.year.toString();

    final hora = fechaLocal.hour.toString().padLeft(2, '0');
    final minuto = fechaLocal.minute.toString().padLeft(2, '0');

    return '$dia/$mes/$anio - $hora:$minuto';
  }
}