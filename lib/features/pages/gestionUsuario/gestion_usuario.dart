import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

import '../../services/servicesAuth/autenticacion_services.dart';
import '../../services/servicesGeneralsUser/servicesGeneralUser.dart';
import '../../services/storage/storage_service.dart';

import '../../styles/estilos_texto_gertion_usuarios.dart';
import '../../utils/utilsMensajes/mensaje_scaffold.dart';

import '../../widgets/widgetsAuth/boton_azul.dart';
import '../../widgets/widgetsAuth/contenedor_formulario.dart';
import '../../widgets/widgetsAuth/texto_formulario.dart';

class GestionUsuario extends StatefulWidget {
  const GestionUsuario({super.key});

  @override
  State<GestionUsuario> createState() => _GestionUsuarioState();
}

class _GestionUsuarioState extends State<GestionUsuario> {
  final GlobalKey<FormBuilderState> _llaveFormulario =
      GlobalKey<FormBuilderState>();

  bool _cargandoCerrarSesion = false;
  bool _cargandoImagen = false;
  bool _cargandoNombre = false;
  bool _cargandoImagenGuardada = false;
  String _rutaImagenUsuario = '';

  @override
  void initState() {
    super.initState();
    cargarImagenUsuarioGuardada();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _avatarConBotonCamara(),

              const SizedBox(height: 20),

              _datosUsuario(),

              const SizedBox(height: 20),

              _formularioCambioNombre(),

              const SizedBox(height: 20),

              BotonAzul(
                text: 'Cerrar sesión',
                onPressed: () {
                  if (!_cargandoCerrarSesion) {
                    verificarCerrarSesion();
                  }
                },
                loading: _cargandoCerrarSesion,
                icono: const Icon(Icons.logout),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _avatarConBotonCamara() {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        _cargandoImagenGuardada
            ? CircleAvatar(
                radius: 58,
                backgroundColor: Colors.grey.shade200,
                child: const CircularProgressIndicator(strokeWidth: 2),
              )
            : avatarUsuario(),

        InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: _cargandoImagen ? null : cargarImagenPath,
          child: CircleAvatar(
            radius: 20,
            backgroundColor: Colors.blue,
            child: _cargandoImagen
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.camera_alt, color: Colors.white, size: 21),
          ),
        ),
      ],
    );
  }

  Widget avatarUsuario() {
    return CircleAvatar(
      radius: 58,
      backgroundColor: Colors.grey.shade200,
      child: _rutaImagenUsuario.trim().isEmpty
          ? const Icon(Icons.person, color: Colors.blue, size: 58)
          : ClipOval(
              child: Image.network(
                _rutaImagenUsuario,
                width: 116,
                height: 116,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  }

                  return const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  debugPrint('Error cargando imagen del usuario: $error');

                  return const Icon(
                    Icons.person,
                    color: Colors.blue,
                    size: 58,
                  );
                },
              ),
            ),
    );
  }

  Widget _datosUsuario() {
    return Column(
      children: [
        Text(
          Servicesgneraluser().getNombreUsuarioActual(),
          textAlign: TextAlign.center,
          style: EstilosTextoGertionUsuarios().estiloNombreUsuario,
        ),

        const SizedBox(height: 4),

        Text(
          Servicesgneraluser().getCorreUser(),
          textAlign: TextAlign.center,
          style: EstilosTextoGertionUsuarios().estiloCorreoUsuario,
        ),
      ],
    );
  }

  Widget _formularioCambioNombre() {
    return ContenedorFormulario(
      child: FormBuilder(
        key: _llaveFormulario,
        child: Column(
          children: [
            TextoFormulario(
              nombre: "actualizarNombreUsuario",
              labelText: "Nuevo nombre de usuario",
              hintText: Servicesgneraluser().getNombreUsuarioActual(),
              prefixIcon: Icons.account_circle_outlined,
              keyboardType: TextInputType.text,
            ),

            const SizedBox(height: 12),

            BotonAzul(
              text: 'Actualizar nombre',
              onPressed: () {
                if (!_cargandoNombre) {
                  actualizarNombreUsuario();
                }
              },
              loading: _cargandoNombre,
              icono: const Icon(Icons.save_outlined),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> cargarImagenUsuarioGuardada() async {
    try {
      setState(() {
        _cargandoImagenGuardada = true;
      });

      final String urlGuardada =
          await Servicesgneraluser().obtenerFotoUsuarioActual();

      if (!mounted) return;

      setState(() {
        _rutaImagenUsuario = urlGuardada;
        _cargandoImagenGuardada = false;
      });
    } catch (e) {
      debugPrint('Error cargando imagen guardada del usuario: $e');

      if (!mounted) return;

      setState(() {
        _cargandoImagenGuardada = false;
      });
    }
  }

  Future<void> cargarImagenPath() async {
    const String nombreCarpetaStorage = "imgUsuarios";

    try {
      setState(() {
        _cargandoImagen = true;
      });

      final rutaStorage = await StorageService().cargarImagen(
        nombreCarpetaStorage,
      );

      if (rutaStorage.toString().trim().isEmpty) {
        if (!mounted) return;

        setState(() {
          _cargandoImagen = false;
        });

        MensajeScaffold.mostrarMensaje(
          context,
          'No se seleccionó ninguna imagen',
        );

        return;
      }

      final urlImagen = await StorageService().obtenerUrlImagen(
        rutaStorage,
        nombreCarpetaStorage,
      );

      if (urlImagen.toString().trim().isEmpty) {
        if (!mounted) return;

        setState(() {
          _cargandoImagen = false;
        });

        MensajeScaffold.mostrarMensaje(
          context,
          'No se pudo obtener la URL de la imagen',
        );

        return;
      }

      final respuestaGuardado =
          await Servicesgneraluser().actualizarFotoUsuarioActual(urlImagen);

      if (!respuestaGuardado) {
        if (!mounted) return;

        setState(() {
          _cargandoImagen = false;
        });

        MensajeScaffold.mostrarMensaje(
          context,
          'La imagen se subió, pero no se pudo guardar la URL',
        );

        return;
      }

      if (!mounted) return;

      setState(() {
        _rutaImagenUsuario = urlImagen;
        _cargandoImagen = false;
      });

      debugPrint("URL imagen usuario: $_rutaImagenUsuario");

      MensajeScaffold.mostrarMensaje(
        context,
        'Imagen actualizada correctamente',
      );
    } catch (e) {
      debugPrint('Error al cargar imagen del usuario: $e');

      if (!mounted) return;

      setState(() {
        _cargandoImagen = false;
      });

      MensajeScaffold.mostrarMensaje(context, 'Error al cargar la imagen');
    }
  }

  Future<void> verificarCerrarSesion() async {
    final servicio = AutenticacionServices();

    try {
      setState(() {
        _cargandoCerrarSesion = true;
      });

      final respuesta = await servicio.cerrarSesion();

      if (!mounted) return;

      if (respuesta) {
        MensajeScaffold.mostrarMensaje(
          context,
          'Redirigiendo al inicio de sesión',
        );

        Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
      } else {
        setState(() {
          _cargandoCerrarSesion = false;
        });

        MensajeScaffold.mostrarMensaje(context, 'No se pudo cerrar sesión');
      }
    } catch (e) {
      debugPrint('Error al cerrar sesión: $e');

      if (!mounted) return;

      setState(() {
        _cargandoCerrarSesion = false;
      });

      MensajeScaffold.mostrarMensaje(context, 'Error al cerrar sesión');
    }
  }

  Future<void> actualizarNombreUsuario() async {
    _llaveFormulario.currentState?.save();

    final valores = _llaveFormulario.currentState?.value;
    final nuevoNombre = valores?['actualizarNombreUsuario'];

    if (nuevoNombre == null || nuevoNombre.toString().trim().isEmpty) {
      MensajeScaffold.mostrarMensaje(
        context,
        'Debes ingresar un nombre válido',
      );
      return;
    }

    final servicio = AutenticacionServices();

    try {
      setState(() {
        _cargandoNombre = true;
      });

      final respuesta = await servicio.actualizarNombreUsuario(
        nuevoNombre.toString().trim(),
      );

      if (!mounted) return;

      setState(() {
        _cargandoNombre = false;
      });

      if (respuesta) {
        MensajeScaffold.mostrarMensaje(
          context,
          'Nombre actualizado correctamente',
        );
      } else {
        MensajeScaffold.mostrarMensaje(
          context,
          'No se logró actualizar el nombre',
        );
      }
    } catch (e) {
      debugPrint('Error al actualizar nombre: $e');

      if (!mounted) return;

      setState(() {
        _cargandoNombre = false;
      });

      MensajeScaffold.mostrarMensaje(context, 'Error al actualizar el nombre');
    }
  }
}