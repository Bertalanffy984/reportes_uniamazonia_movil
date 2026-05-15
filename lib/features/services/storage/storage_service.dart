import 'dart:io' show File;

import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _supabase = Supabase.instance.client;

class StorageService {
  final ImagePicker _picker = ImagePicker();

  Future<XFile?> seleccionarImagenDesdeFuente(ImageSource source) async {
    try {
      return await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );
    } catch (e) {
      debugPrint('Error seleccionando imagen: $e');
      return null;
    }
  }

  Future<String> cargarImagenDesdeArchivo(
    String nombreCarpetaStorage,
    XFile pickedFile,
  ) async {
    String ruta = '';

    final nombreImagen =
        '${DateTime.now().millisecondsSinceEpoch}_${pickedFile.name}';

    final usuarioId = _supabase.auth.currentUser?.id;

    if (usuarioId == null || usuarioId.trim().isEmpty) {
      return ruta;
    }

    final path = '$usuarioId/$nombreImagen';

    try {
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();

        await _supabase.storage.from(nombreCarpetaStorage).uploadBinary(
              path,
              bytes,
              fileOptions: const FileOptions(
                cacheControl: '3600',
                upsert: false,
              ),
            );
      } else {
        final archivo = File(pickedFile.path);

        await _supabase.storage.from(nombreCarpetaStorage).upload(
              path,
              archivo,
              fileOptions: const FileOptions(
                cacheControl: '3600',
                upsert: false,
              ),
            );
      }

      ruta = path;
    } catch (e) {
      debugPrint('Error cargando imagen nueva: $e');
    }

    return ruta;
  }

  Future<String> sobrescribirImagenDesdeArchivo(
    String nombreCarpetaStorage,
    String pathAnterior,
    XFile pickedFile,
  ) async {
    String ruta = '';

    if (pathAnterior.trim().isEmpty) {
      return ruta;
    }

    try {
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();

        await _supabase.storage.from(nombreCarpetaStorage).uploadBinary(
              pathAnterior,
              bytes,
              fileOptions: const FileOptions(
                cacheControl: '3600',
                upsert: true,
              ),
            );
      } else {
        final archivo = File(pickedFile.path);

        await _supabase.storage.from(nombreCarpetaStorage).upload(
              pathAnterior,
              archivo,
              fileOptions: const FileOptions(
                cacheControl: '3600',
                upsert: true,
              ),
            );
      }

      ruta = pathAnterior;
    } catch (e) {
      debugPrint('Error sobrescribiendo imagen: $e');
    }

    return ruta;
  }

  Future<String> cargarImagen(String nombreCarpetaStorage) async {
    final pickedFile = await seleccionarImagenDesdeFuente(
      ImageSource.gallery,
    );

    if (pickedFile == null) {
      return '';
    }

    return cargarImagenDesdeArchivo(
      nombreCarpetaStorage,
      pickedFile,
    );
  }

  Future<String> sobrescribirImagen(
    String nombreCarpetaStorage,
    String pathAnterior,
  ) async {
    final pickedFile = await seleccionarImagenDesdeFuente(
      ImageSource.gallery,
    );

    if (pickedFile == null) {
      return '';
    }

    return sobrescribirImagenDesdeArchivo(
      nombreCarpetaStorage,
      pathAnterior,
      pickedFile,
    );
  }

  Future<String> obtenerUrlImagen(
    String path,
    String nombreCarpetaStorage, {
    bool agregarVersion = false,
  }) async {
    try {
      final pathLimpio = path.split('?').first;

      final url = _supabase.storage
          .from(nombreCarpetaStorage)
          .getPublicUrl(pathLimpio);

      if (agregarVersion) {
        return '$url?v=${DateTime.now().millisecondsSinceEpoch}';
      }

      return url;
    } catch (e) {
      debugPrint('Error obteniendo URL de imagen: $e');
      return '';
    }
  }

  String obtenerPathDesdeUrlPublica(String url, String nombreCarpetaStorage) {
    if (url.trim().isEmpty) {
      return '';
    }

    final separador = '/storage/v1/object/public/$nombreCarpetaStorage/';

    if (!url.contains(separador)) {
      return '';
    }

    return url.split(separador).last;
  }
}