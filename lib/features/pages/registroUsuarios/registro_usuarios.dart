import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

import '../../services/servicesAuth/autenticacion_services.dart';
import '../../utils/utilsFormularios/validaciones_formularios.dart';
import '../../widgets/widgetsAuth/boton_azul.dart';
import '../../widgets/widgetsAuth/contenedor_formulario.dart';
import '../../widgets/widgetsAuth/contrasenia_formulario.dart';
import '../../widgets/widgetsAuth/logo_aplicacion.dart';
import '../../widgets/widgetsAuth/texto_formulario.dart';
import '../../utils/utilsMensajes/mensaje_scaffold.dart';

class RegistroUsuarios extends StatefulWidget {
  const RegistroUsuarios({super.key});

  @override
  State<RegistroUsuarios> createState() => _RegistroUsuarios();
}

class _RegistroUsuarios extends State<RegistroUsuarios> {
  final _llaveFormulario = GlobalKey<FormBuilderState>();
  bool _cargando = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              children: [
                const LogoAutenticacion(altura: 0.23, ancho: 0.35, padding: 40),
                ContenedorFormulario(
                  child: FormBuilder(
                    key: _llaveFormulario,
                    child: Column(children: contenidoFormulario),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> get contenidoFormulario => [
        const Text(
          'Crear cuenta',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Registra tus datos para empezar a reportar incidencias',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 25),
        const TextoFormulario(
          nombre: 'nombreUsuario',
          labelText: 'Nombre completo',
          hintText: 'Camilo Vargas',
          prefixIcon: Icons.account_circle_outlined,
          keyboardType: TextInputType.text,
          validator: ValidacionesFormularios.obligatorio,
        ),
        const SizedBox(height: 18),
        const TextoFormulario(
          nombre: 'correo',
          labelText: 'Correo electrónico',
          hintText: 'ejemplo@correo.com',
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          validator: ValidacionesFormularios.correo,
        ),
        const SizedBox(height: 18),
        const ContraseniaFormulario(
          name: 'contrasenia',
          labelText: 'Contraseña',
          validator: ValidacionesFormularios.contrasenia,
        ),
        const SizedBox(height: 18),
        const ContraseniaFormulario(
          name: 'confirmacionContrasenia',
          labelText: 'Confirme su contraseña',
          validator: ValidacionesFormularios.contrasenia,
        ),
        const SizedBox(height: 18),
        BotonAzul(
          text: 'Crear cuenta',
          loading: _cargando,
          onPressed: validarRegistro,
        ),
      ];

  Future<void> validarRegistro() async {
    if (_cargando) return;

    final formularioValido =
        _llaveFormulario.currentState?.saveAndValidate() ?? false;

    if (!formularioValido) {
      MensajeScaffold.mostrarMensaje(context, 'Completa correctamente todos los campos');
      return;
    }

    final valores = _llaveFormulario.currentState?.value ?? {};

    final nombreUsuario = valores['nombreUsuario']?.toString().trim() ?? '';
    final correo = valores['correo']?.toString().trim() ?? '';
    final contrasenia = valores['contrasenia']?.toString().trim() ?? '';
    final confirmacionContrasenia =
        valores['confirmacionContrasenia']?.toString().trim() ?? '';

    if (contrasenia != confirmacionContrasenia) {
      MensajeScaffold.mostrarMensaje(context, 'Las contraseñas no coinciden');
      return;
    }

    setState(() {
      _cargando = true;
    });

    try {
      final authServices = AutenticacionServices();

      final respuesta = await authServices.crearUsuario(
        nombreUsuario,
        correo,
        contrasenia,
        confirmacionContrasenia,
      );

      if (!mounted) return;

      if (respuesta.user == null) {
        MensajeScaffold.mostrarMensaje(context, 'No se pudo completar el registro');
        return;
      }

      if (respuesta.session == null) {
        MensajeScaffold.mostrarMensaje(context, 
          'Cuenta creada. Revisa tu correo y confirma tu cuenta antes de iniciar sesión.',
        );

        Navigator.pop(context);
        return;
      }

      MensajeScaffold.mostrarMensaje(context, 'Cuenta creada correctamente');

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/bienvenida',
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      MensajeScaffold.mostrarMensaje(context, 'Error en el registro: $e');
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

}
