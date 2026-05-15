import 'dart:io' show File;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/storage/storage_service.dart';
import '../../utils/utilsMensajes/mensaje_scaffold.dart';


class SubirImagen extends StatefulWidget {
  final void Function(String urlImagen) onImagenSeleccionada;
  final bool modoEdicion;
  final String? imagenActualUrl;
  final String nombreBucketStorage;

  const SubirImagen({
    super.key,
    required this.onImagenSeleccionada,
    this.modoEdicion = false,
    this.imagenActualUrl,
    this.nombreBucketStorage = 'imagenesMobileUdla',
  });

  @override
  State<SubirImagen> createState() => _SubirImagenState();
}

class _SubirImagenState extends State<SubirImagen> {
  bool _cargandoImagen = false;
  String _urlVistaPrevia = '';

  @override
  void initState() {
    super.initState();
    _urlVistaPrevia = widget.imagenActualUrl ?? '';
  }

  @override
  void didUpdateWidget(covariant SubirImagen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.imagenActualUrl != widget.imagenActualUrl) {
      _urlVistaPrevia = widget.imagenActualUrl ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _cargandoImagen ? null : mostrarOpcionesImagen,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 150),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: _contenidoImagen(),
      ),
    );
  }

  Widget _contenidoImagen() {
    if (_cargandoImagen) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(strokeWidth: 2),
            SizedBox(height: 12),
            Text(
              'Cargando imagen...',
              style: TextStyle(color: Colors.black54, fontSize: 14),
            ),
          ],
        ),
      );
    }

    if (_urlVistaPrevia.trim().isNotEmpty) {
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              width: double.infinity,
              height: 170,
              child: Image.network(
                _urlVistaPrevia,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _placeholderImagen();
                },
              ),
            ),
          ),

          Positioned(
            right: 10,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.65),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                widget.modoEdicion ? 'Cambiar imagen' : 'Imagen seleccionada',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return _placeholderImagen();
  }

  Widget _placeholderImagen() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 28, horizontal: 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_upload_outlined, size: 48, color: Colors.blue),
          SizedBox(height: 10),
          Text(
            'Seleccionar imagen',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          SizedBox(height: 4),
          Text(
            'Toca aquí para elegir de galería o tomar una foto',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Future<void> mostrarOpcionesImagen() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const Text(
                  'Agregar imagen',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('Seleccionar desde galería'),
                  subtitle: const Text(
                    'Usar una imagen guardada en el dispositivo',
                  ),
                  onTap: () {
                    Navigator.pop(context, ImageSource.gallery);
                  },
                ),

                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: const Text('Tomar foto'),
                  subtitle: const Text('Abrir la cámara del dispositivo'),
                  onTap: () {
                    Navigator.pop(context, ImageSource.camera);
                  },
                ),

                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );

    if (source == null) return;

    await seleccionarImagen(source);
  }

  Future<void> seleccionarImagen(ImageSource source) async {
    try {
      final storage = StorageService();

      final pickedFile = await storage.seleccionarImagenDesdeFuente(source);

      if (pickedFile == null) {
        if (!mounted) return;
        // ScaffoldMensaje.mensajeScaffold(
        //   'No se seleccionó ninguna imagen',
        //   context,
        // );
        return;
      }

      final aceptada = await _confirmarImagenSeleccionada(pickedFile);

      if (!aceptada) {
        return;
      }

      if (!mounted) return;

      setState(() {
        _cargandoImagen = true;
      });

      String urlFinal = '';

      if (widget.modoEdicion &&
          widget.imagenActualUrl != null &&
          widget.imagenActualUrl!.trim().isNotEmpty) {
        final pathAnterior = storage.obtenerPathDesdeUrlPublica(
          widget.imagenActualUrl!,
          widget.nombreBucketStorage,
        );

        if (pathAnterior.trim().isNotEmpty) {
          final nuevaRuta = await storage.sobrescribirImagenDesdeArchivo(
            widget.nombreBucketStorage,
            pathAnterior,
            pickedFile,
          );

          if (nuevaRuta.trim().isNotEmpty) {
            urlFinal = await storage.obtenerUrlImagen(
              nuevaRuta,
              widget.nombreBucketStorage,
              agregarVersion: true,
            );
          }
        }
      }

      if (urlFinal.trim().isEmpty) {
        final nuevaRuta = await storage.cargarImagenDesdeArchivo(
          widget.nombreBucketStorage,
          pickedFile,
        );

        if (nuevaRuta.trim().isNotEmpty) {
          urlFinal = await storage.obtenerUrlImagen(
            nuevaRuta,
            widget.nombreBucketStorage,
            agregarVersion: true,
          );
        }
      }

      if (!mounted) return;

      if (urlFinal.trim().isEmpty) {
        setState(() {
          _cargandoImagen = false;
        });

        MensajeScaffold.mostrarMensaje(context, 'No se pudo cargar la imagen');

        return;
      }

      setState(() {
        _urlVistaPrevia = urlFinal;
        _cargandoImagen = false;
      });

      widget.onImagenSeleccionada(urlFinal);
    } catch (e) {
      debugPrint('Error seleccionando imagen: $e');

      if (!mounted) return;

      setState(() {
        _cargandoImagen = false;
      });

      MensajeScaffold.mostrarMensaje(context, 'Error al cargar la imagen');
    }
  }

  Future<bool> _confirmarImagenSeleccionada(XFile pickedFile) async {
    if (!mounted) return false;

    final bytes = kIsWeb ? await pickedFile.readAsBytes() : null;

    final resultado = await showDialog<bool>(
      // ignore: use_build_context_synchronously
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirmar imagen'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: double.infinity,
                  height: 230,
                  child: kIsWeb
                      ? Image.memory(bytes!, fit: BoxFit.cover)
                      : Image.file(File(pickedFile.path), fit: BoxFit.cover),
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                '¿Quieres usar esta imagen para el reporte?',
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Aceptar y subir'),
            ),
          ],
        );
      },
    );

    return resultado ?? false;
  }
}
