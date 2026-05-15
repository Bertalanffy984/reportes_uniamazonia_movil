import 'package:flutter/material.dart';

import '../../services/servicesGeneralsUser/servicesGeneralUser.dart';
import '../widgetsBienvenida/texto_decorado.dart';

class ContenidoAppBar extends StatefulWidget {
  const ContenidoAppBar({super.key});

  @override
  State<ContenidoAppBar> createState() => _ContenidoAppBarState();
}

class _ContenidoAppBarState extends State<ContenidoAppBar> {
  String _rutaImagenUsuario = '';

  @override
  void initState() {
    super.initState();
    cargarImagenUsuarioGuardada();
  }

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: listContenidoAppbar);
  }

  List<Widget> get listContenidoAppbar => [
        IconButton(
          icon: CircleAvatar(
            backgroundColor: Colors.blue.shade100,
            child: _rutaImagenUsuario.trim().isEmpty
                ? const Icon(Icons.person, color: Colors.blue)
                : ClipOval(
                    child: SizedBox(
                      width: 37,
                      height: 37,
                      child: Image.network(
                        _rutaImagenUsuario,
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
                          debugPrint(
                            'Error cargando imagen del usuario: $error',
                          );

                          return const Icon(
                            Icons.person,
                            color: Colors.blue,
                            size: 24,
                          );
                        },
                      ),
                    ),
                  ),
          ),
          onPressed: () {
            Navigator.pushNamed(context, '/gestion_usuario');
          },
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bienvenido', style: TextoDecorado.textBienvenidaBar),
            Text(nombreUsuario, style: TextoDecorado.textNombreBar),
          ],
        ),
      ];

  String get nombreUsuario {
    final serviGeneralUser = Servicesgneraluser();
    return serviGeneralUser.getNombreUsuarioActual();
  }

  Future<void> cargarImagenUsuarioGuardada() async {
    try {
      final String urlGuardada =
          await Servicesgneraluser().obtenerFotoUsuarioActual();

      if (!mounted) return;

      setState(() {
        _rutaImagenUsuario = urlGuardada;
      });
    } catch (e) {
      debugPrint('Error cargando imagen guardada del usuario: $e');
    }
  }
}
