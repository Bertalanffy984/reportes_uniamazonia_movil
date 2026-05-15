class ValidacionesFormularios {
  
  ValidacionesFormularios._();
  static String? obligatorio(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Este campo es obligatorio';
    }
    return null;
  }

  static String? correo(String? value) {
    final obligatorioError = obligatorio(value);

    if (obligatorioError != null) {
      return obligatorioError;
    }

    final correoLimpio = value!.trim();
    final expresionCorreo = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!expresionCorreo.hasMatch(correoLimpio)) {
      return 'Ingresa un correo válido';
    }

    return null;
  }

  static String? contrasenia(String? value) {
    final obligatorioError = obligatorio(value);

    if (obligatorioError != null) {
      return obligatorioError;
    }

    if (value!.trim().length < 6) {
      return 'La contraseña debe tener mínimo 6 caracteres';
    }

    return null;
  }

  static String? ubicacionSeleccionada(Map<String, dynamic>? valor) {
    if (valor == null) {
      return 'Selecciona la ubicación del reporte';
    }

    final ubicacionTexto = valor['ubicacionTexto']?.toString().trim() ?? '';
    final latitud = valor['latitud']?.toString().trim() ?? '';
    final longitud = valor['longitud']?.toString().trim() ?? '';

    if (ubicacionTexto.isEmpty || latitud.isEmpty || longitud.isEmpty) {
      return 'Confirma una ubicación válida en el mapa';
    }

    final latitudNumero = double.tryParse(latitud.replaceAll(',', '.'));
    final longitudNumero = double.tryParse(longitud.replaceAll(',', '.'));

    if (latitudNumero == null || longitudNumero == null) {
      return 'La latitud y longitud no son válidas';
    }

    return null;
  }
}
