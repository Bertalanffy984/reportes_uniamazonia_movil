import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _supabase = Supabase.instance.client;

class AutenticacionServices {
  Future<AuthResponse> iniciarSesion(String correo, String contrasenia) async {
    return _supabase.auth.signInWithPassword(
      email: correo.trim(),
      password: contrasenia.trim(),
    );
  }

  Future<AuthResponse> crearUsuario(
    String nombreCom,
    String correo,
    String contrasenia,
    String confContrasenia,
  ) async {
    final nombreLimpio = nombreCom.trim();
    final correoLimpio = correo.trim();
    final contraseniaLimpia = contrasenia.trim();
    final confirmacionLimpia = confContrasenia.trim();

    if (nombreLimpio.isEmpty) {
      throw Exception('El nombre completo es obligatorio');
    }

    if (correoLimpio.isEmpty) {
      throw Exception('El correo es obligatorio');
    }

    if (contraseniaLimpia.isEmpty || confirmacionLimpia.isEmpty) {
      throw Exception('La contraseña es obligatoria');
    }

    if (contraseniaLimpia != confirmacionLimpia) {
      throw Exception('Las contraseñas no coinciden');
    }

    final response = await _supabase.auth.signUp(
      email: correoLimpio,
      password: contraseniaLimpia,
      data: {'nombreCompleto': nombreLimpio},
    );

    final usuarioCreado = response.user;

    if (usuarioCreado == null) {
      throw Exception('No se pudo crear el usuario en Auth');
    }

    await asegurarUsuarioEnTabla(
      id: usuarioCreado.id,
      nombreCompleto: nombreLimpio,
    );

    return response;
  }

  Future<void> asegurarUsuarioEnTabla({
    required String id,
    required String nombreCompleto,
  }) async {
    await _supabase.from('Usuario').upsert({
      'usuarioId': id,
      'nombreCompleto': nombreCompleto,
    }, onConflict: 'usuarioId');
  }

  Future<bool> cerrarSesion() async {
    try {
      await _supabase.auth.signOut(scope: SignOutScope.local);
      return true;
    } catch (e) {
      debugPrint('Error al cerrar sesión: $e');
      return false;
    }
  }

  Future<bool> actualizarNombreUsuario(String nuevoNombre) async {
    try {
      final nombreLimpio = nuevoNombre.trim();

      if (nombreLimpio.isEmpty) {
        return false;
      }

      final usuarioActual = _supabase.auth.currentUser;

      if (usuarioActual == null) {
        return false;
      }

      final metadataActual = Map<String, dynamic>.from(
        usuarioActual.userMetadata ?? {},
      );
      metadataActual['nombreCompleto'] = nombreLimpio;

      await _supabase.auth.updateUser(
        UserAttributes(data: metadataActual),
      );

      await _supabase
          .from('Usuario')
          .update({'nombreCompleto': nombreLimpio})
          .eq('usuarioId', usuarioActual.id);

      return true;
    } catch (e) {
      debugPrint('Error al actualizar nombre: $e');
      return false;
    }
  }
}
