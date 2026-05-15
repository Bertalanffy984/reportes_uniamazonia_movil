import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _supabase = Supabase.instance.client;

class Servicesgneraluser {
  User? get user => _supabase.auth.currentUser;

  String getNombreUsuarioActual() {
    return user?.userMetadata?['nombreCompleto']?.toString() ?? 'Usuario';
  }

  String? getIdUsuarioActual() {
    return user?.id;
  }

  String getCorreUser() {
    return user?.email ?? 'Sin correo';
  }

  String getFotoUsuarioActual() {
    final metadata = user?.userMetadata;

    return metadata?['fotoUrl']?.toString() ??
        metadata?['avatar_url']?.toString() ??
        '';
  }

  Future<String> obtenerFotoUsuarioActual() async {
    try {
      final usuarioActual = user;

      if (usuarioActual == null) {
        return '';
      }

      final metadata = usuarioActual.userMetadata;

      return metadata?['fotoUrl']?.toString() ??
          metadata?['avatar_url']?.toString() ??
          '';
    } catch (e) {
      debugPrint('Error obteniendo foto del usuario: $e');
      return '';
    }
  }

  Future<bool> actualizarFotoUsuarioActual(String urlImagen) async {
    try {
      final usuarioActual = user;

      if (usuarioActual == null) {
        return false;
      }

      final metadataActual = Map<String, dynamic>.from(
        usuarioActual.userMetadata ?? {},
      );

      metadataActual['fotoUrl'] = urlImagen;
      metadataActual['avatar_url'] = urlImagen;

      await _supabase.auth.updateUser(UserAttributes(data: metadataActual));

      return true;
    } catch (e) {
      debugPrint('Error actualizando foto del usuario: $e');
      return false;
    }
  }

  Future<String> obtenerRolUsuarioActual() async {
    try {
      final usuarioId = getIdUsuarioActual();

      if (usuarioId == null || usuarioId.trim().isEmpty) {
        return 'reportante';
      }

      final respuesta = await _supabase
          .from('Usuario')
          .select('rol')
          .eq('usuarioId', usuarioId)
          .maybeSingle();

      return respuesta?['rol']?.toString() ?? 'reportante';
    } catch (e) {
      debugPrint('Error obteniendo rol del usuario: $e');
      return 'reportante';
    }
  }

  Future<bool> esAdministrador() async {
    final rol = await obtenerRolUsuarioActual();
    return rol == 'admin';
  }
}

// Alias con nombre corregido para poder migrar poco a poco sin romper imports existentes.
typedef ServicesGeneralUser = Servicesgneraluser;
