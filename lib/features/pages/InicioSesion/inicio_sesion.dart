import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

import '../../services/servicesAuth/autenticacion_services.dart';
import '../../utils/utilsFormularios/validaciones_formularios.dart';
import '../../widgets/widgetsAuth/boton_azul.dart';
import '../../widgets/widgetsAuth/contenedor_formulario.dart';
import '../../widgets/widgetsAuth/contrasenia_formulario.dart';
import '../../widgets/widgetsAuth/logo_aplicacion.dart';
import '../../widgets/widgetsAuth/texto_enlaces.dart';
import '../../widgets/widgetsAuth/texto_formulario.dart';
import '../../utils/utilsMensajes/mensaje_scaffold.dart';

class InicioSesion extends StatefulWidget {
  const InicioSesion({super.key});

  @override
  State<InicioSesion> createState() => _InicioSesionState();
}

class _InicioSesionState extends State<InicioSesion> {
  final _llaveFormulario = GlobalKey<FormBuilderState>();
  bool _cargando = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(children: contenidoFormInicio),
          ),
        ),
      ),
    );
  }

  List<Widget> get contenidoFormInicio => [
    const LogoAutenticacion(altura: 0.23, ancho: 0.35, padding: 40),
    ContenedorFormulario(
      child: FormBuilder(
        key: _llaveFormulario,
        child: Column(
          children: [
            const Text(
              'Bienvenido de vuelta',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ingresa tus credenciales para acceder a tu cuenta',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 25),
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
              validator: ValidacionesFormularios.obligatorio,
            ),
            const TextoEnlaces(
              contenido: 'Recuperar contraseña',
              alineacion: Alignment.centerLeft,
              rutaPagina: '',
            ),
            const SizedBox(height: 24),
            BotonAzul(
              text: 'Iniciar sesión',
              loading: _cargando,
              onPressed: _validarSesion,
            ),
            const TextoEnlaces(
              contenido: '¿No tienes una cuenta? Crear una cuenta',
              alineacion: Alignment.center,
              rutaPagina: '/registro_usuario',
            ),
          ],
        ),
      ),
    ),
  ];

  Future<void> _validarSesion() async {
    if (_cargando) return;

    final formularioValido =
        _llaveFormulario.currentState?.saveAndValidate() ?? false;

    if (!formularioValido) {
      MensajeScaffold.mostrarMensaje(context, 'Completa correctamente todos los campos');
      return;
    }

    final valores = _llaveFormulario.currentState?.value ?? {};
    final correo = valores['correo']?.toString().trim() ?? '';
    final contrasenia = valores['contrasenia']?.toString().trim() ?? '';

    setState(() => _cargando = true);

    try {
      final authService = AutenticacionServices();
      final respuesta = await authService.iniciarSesion(correo, contrasenia);

      if (!mounted) return;

      if (respuesta.session != null) {
        Navigator.pushReplacementNamed(context, '/bienvenida');
        return;
      }

      MensajeScaffold.mostrarMensaje(context, 
        'No se pudo iniciar sesión. Revisa tus credenciales e intenta nuevamente.',
      );
    } catch (e) {
      if (!mounted) return;

      MensajeScaffold.mostrarMensaje(context, 
        'Error al iniciar sesión. Intenta nuevamente o crea una cuenta.',
      );
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

}
