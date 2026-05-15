import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class ServiceUbicacion {
  Future<Position> obtenerUbicacionActual() async {
    final servicioActivo = await Geolocator.isLocationServiceEnabled();

    if (!servicioActivo) {
      throw Exception(
        'El servicio de ubicación está desactivado. Activa la ubicación del dispositivo.',
      );
    }

    LocationPermission permiso = await Geolocator.checkPermission();

    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }

    if (permiso == LocationPermission.denied) {
      throw Exception(
        'El permiso de ubicación fue denegado. Debes permitir la ubicación para seleccionar el punto del reporte.',
      );
    }

    if (permiso == LocationPermission.deniedForever) {
      throw Exception(
        'El permiso de ubicación está denegado permanentemente. Actívalo desde los ajustes de la aplicación.',
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }

  Future<String> obtenerTextoDesdeCoordenadas({
    required double latitud,
    required double longitud,
  }) async {
    try {
      await setLocaleIdentifier('es_CO');

      final lugares = await placemarkFromCoordinates(latitud, longitud);

      if (lugares.isEmpty) {
        return _textoPorDefecto(latitud, longitud);
      }

      final lugar = lugares.first;

      final partes =
          [
                lugar.street,
                lugar.subLocality,
                lugar.locality,
                lugar.administrativeArea,
                lugar.country,
              ]
              .where((parte) => parte != null && parte.trim().isNotEmpty)
              .map((parte) => parte!.trim())
              .toList();

      if (partes.isEmpty) {
        return _textoPorDefecto(latitud, longitud);
      }

      return partes.join(', ');
    } catch (_) {
      return _textoPorDefecto(latitud, longitud);
    }
  }

  Future<void> abrirConfiguracionApp() async {
    await Geolocator.openAppSettings();
  }

  Future<void> abrirConfiguracionUbicacion() async {
    await Geolocator.openLocationSettings();
  }

  String _textoPorDefecto(double latitud, double longitud) {
    return '${latitud.toStringAsFixed(6)}, ${longitud.toStringAsFixed(6)}';
  }
}
