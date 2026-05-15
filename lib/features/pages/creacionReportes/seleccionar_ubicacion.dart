import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../services/serviceUbicacion/service_ubicacion.dart';
import '../../utils/utilsMensajes/mensaje_scaffold.dart';

class SeleccionarUbicacionPage extends StatefulWidget {
  final String? ubicacionTextoInicial;
  final String? latitudInicial;
  final String? longitudInicial;

  const SeleccionarUbicacionPage({
    super.key,
    this.ubicacionTextoInicial,
    this.latitudInicial,
    this.longitudInicial,
  });

  @override
  State<SeleccionarUbicacionPage> createState() =>
      _SeleccionarUbicacionPageState();
}

class _SeleccionarUbicacionPageState extends State<SeleccionarUbicacionPage> {
  final MapController _mapController = MapController();
  final ServiceUbicacion _serviceUbicacion = ServiceUbicacion();

  LatLng? _puntoSeleccionado;

  String _ubicacionTexto = '';
  String? _mensajeError;

  bool _cargandoInicial = true;
  bool _cargandoDireccion = false;

  @override
  void initState() {
    super.initState();
    _cargarUbicacionInicial();
  }

  Future<void> _cargarUbicacionInicial() async {
    setState(() {
      _cargandoInicial = true;
      _mensajeError = null;
    });

    try {
      final puntoGuardado = _obtenerPuntoGuardado();

      if (puntoGuardado != null) {
        final textoInicial = widget.ubicacionTextoInicial?.trim();

        setState(() {
          _puntoSeleccionado = puntoGuardado;
          _ubicacionTexto = textoInicial != null && textoInicial.isNotEmpty
              ? textoInicial
              : 'Ubicación seleccionada';
          _cargandoInicial = false;
        });

        return;
      }

      final posicion = await _serviceUbicacion.obtenerUbicacionActual();

      final puntoActual = LatLng(
        posicion.latitude,
        posicion.longitude,
      );

      final texto = await _serviceUbicacion.obtenerTextoDesdeCoordenadas(
        latitud: puntoActual.latitude,
        longitud: puntoActual.longitude,
      );

      if (!mounted) return;

      setState(() {
        _puntoSeleccionado = puntoActual;
        _ubicacionTexto = texto;
        _cargandoInicial = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _mensajeError = e.toString().replaceFirst('Exception: ', '');
        _cargandoInicial = false;
      });
    }
  }

  LatLng? _obtenerPuntoGuardado() {
    final latitudTexto = widget.latitudInicial?.trim().replaceAll(',', '.');
    final longitudTexto = widget.longitudInicial?.trim().replaceAll(',', '.');

    if (latitudTexto == null ||
        latitudTexto.isEmpty ||
        longitudTexto == null ||
        longitudTexto.isEmpty) {
      return null;
    }

    final latitud = double.tryParse(latitudTexto);
    final longitud = double.tryParse(longitudTexto);

    if (latitud == null || longitud == null) {
      return null;
    }

    return LatLng(latitud, longitud);
  }

  Future<void> _actualizarPuntoSeleccionado(LatLng punto) async {
    setState(() {
      _puntoSeleccionado = punto;
      _cargandoDireccion = true;
    });

    final texto = await _serviceUbicacion.obtenerTextoDesdeCoordenadas(
      latitud: punto.latitude,
      longitud: punto.longitude,
    );

    if (!mounted) return;

    setState(() {
      _ubicacionTexto = texto;
      _cargandoDireccion = false;
    });
  }

  Future<void> _usarUbicacionActual() async {
    try {
      setState(() {
        _cargandoDireccion = true;
        _mensajeError = null;
      });

      final posicion = await _serviceUbicacion.obtenerUbicacionActual();

      final puntoActual = LatLng(
        posicion.latitude,
        posicion.longitude,
      );

      _mapController.move(puntoActual, 17);

      await _actualizarPuntoSeleccionado(puntoActual);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _mensajeError = e.toString().replaceFirst('Exception: ', '');
        _cargandoDireccion = false;
      });
    }
  }

  void _confirmarUbicacion() {
    final punto = _puntoSeleccionado;

    if (punto == null) {
      MensajeScaffold.mostrarMensaje(
        context,
        'Selecciona una ubicación antes de confirmar',
      );
      return;
    }

    Navigator.pop<Map<String, dynamic>>(
      context,
      {
        'ubicacionTexto': _ubicacionTexto.trim().isEmpty
            ? 'Ubicación seleccionada'
            : _ubicacionTexto.trim(),
        'latitud': punto.latitude.toStringAsFixed(7),
        'longitud': punto.longitude.toStringAsFixed(7),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final punto = _puntoSeleccionado;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleccionar ubicación'),
      ),
      body: _cargandoInicial
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _mensajeError != null && punto == null
              ? _vistaError()
              : Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: punto!,
                        initialZoom: 17,
                        onTap: (_, puntoTocado) {
                          _actualizarPuntoSeleccionado(puntoTocado);
                        },
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName:
                              'com.example.my_app_incitech_ua',
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: punto,
                              width: 58,
                              height: 58,
                              child: const Icon(
                                Icons.location_pin,
                                color: Colors.red,
                                size: 58,
                              ),
                            ),
                          ],
                        ),
                        const RichAttributionWidget(
                          attributions: [
                            TextSourceAttribution(
                              'OpenStreetMap contributors',
                            ),
                          ],
                        ),
                      ],
                    ),

                    Positioned(
                      top: 16,
                      right: 16,
                      child: FloatingActionButton.small(
                        onPressed: _usarUbicacionActual,
                        child: const Icon(Icons.my_location),
                      ),
                    ),

                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 16,
                      child: _tarjetaConfirmacion(),
                    ),
                  ],
                ),
    );
  }

  Widget _vistaError() {
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.location_off,
              size: 60,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'No se pudo obtener la ubicación',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _mensajeError ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: _cargarUbicacionInicial,
              icon: const Icon(Icons.refresh),
              label: const Text('Intentar nuevamente'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _serviceUbicacion.abrirConfiguracionApp,
              icon: const Icon(Icons.settings),
              label: const Text('Abrir ajustes de la app'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tarjetaConfirmacion() {
    final punto = _puntoSeleccionado;

    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Row(
              children: [
                Icon(Icons.touch_app),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Toca el mapa para ajustar la ubicación del reporte.',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _cargandoDireccion
                    ? 'Obteniendo dirección...'
                    : _ubicacionTexto,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
            ),

            const SizedBox(height: 8),

            if (punto != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Latitud: ${punto.latitude.toStringAsFixed(7)}\n'
                  'Longitud: ${punto.longitude.toStringAsFixed(7)}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),
              ),

            const SizedBox(height: 14),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _confirmarUbicacion,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Confirmar ubicación'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
