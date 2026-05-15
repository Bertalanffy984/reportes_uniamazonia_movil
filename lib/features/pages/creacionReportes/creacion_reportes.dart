import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

import '../../services/servicesGeneralsUser/servicesGeneralUser.dart';
import '../../services/servicesReportes/service_reportes.dart';

import '../../widgets/widgetsGenerales/contenido_app_bar.dart';
import '../../widgets/widgetsGenerales/barra_inferior_navegacion.dart';

import '../../widgets/widgetsAuth/contenedor_formulario.dart';
import '../../widgets/widgetsAuth/texto_formulario.dart';
import '../../widgets/widgetsAuth/boton_azul.dart';

import '../../widgets/widgetsReportes/estilos_reportes.dart';
import '../../widgets/widgetsReportes/subir_imagen.dart';

import '../../widgets/widgetsNotificaciones/notificaciones.dart';

import '../../models/modelsReportes/models_reportes.dart';
import '../../utils/utilsFormularios/validaciones_formularios.dart';
import '../../pages/creacionReportes/seleccionar_ubicacion.dart';
import '../../utils/utilsMensajes/mensaje_scaffold.dart';

class CreacionReportes extends StatefulWidget {
  final ModelsReportes? reporteEditar;

  const CreacionReportes({super.key, this.reporteEditar});

  @override
  State<CreacionReportes> createState() => _CreacionReportesState();
}

class _CreacionReportesState extends State<CreacionReportes> {
  final GlobalKey<FormBuilderState> _llaveFormulario =
      GlobalKey<FormBuilderState>();

  bool _cargando = false;

  String _rutaImagenSeleccionada = '';

  Key _claveSubirImagen = UniqueKey();

  final List<String> _opcionesTipoReporte = const [
    'Alertas',
    'Incidentes',
    'Emergencias',
    'Seguridad',
    'Vial',
  ];

  bool get _modoEdicion => widget.reporteEditar != null;

  @override
  void initState() {
    super.initState();

    if (_modoEdicion) {
      _rutaImagenSeleccionada = widget.reporteEditar?.imgUrl ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final textoBoton = _modoEdicion
        ? (_cargando ? "Actualizando reporte..." : "Actualizar reporte")
        : (_cargando ? "Creando reporte..." : "Crear reporte");

    return Scaffold(
      appBar: AppBar(
        title: Row(children: [ContenidoAppBar()]),
        actions: const [Notificaciones()],
      ),

      body: SafeArea(
        child: Stack(
          children: [
            AbsorbPointer(
              absorbing: _cargando,
              child: AnimatedOpacity(
                opacity: _cargando ? 0.55 : 1,
                duration: const Duration(milliseconds: 250),
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Center(
                    child: Column(
                      children: [
                        const SizedBox(height: 22),

                        if (_modoEdicion)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 12),
                            child: Text(
                              'Editar reporte',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                          child: ContenedorFormulario(
                            child: FormBuilder(
                              key: _llaveFormulario,
                              initialValue: _valoresInicialesFormulario(),
                              child: Column(
                                children: contenidoFormulario(textoBoton),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            if (_cargando) Positioned.fill(child: _overlayCarga()),
          ],
        ),
      ),

      bottomNavigationBar: BarraInferiorNavegacion(indiceInicial: 3),
    );
  }

  Map<String, dynamic> _valoresInicialesFormulario() {
    if (!_modoEdicion) {
      return {
        'tipo_reporte': _opcionesTipoReporte.first,
        'ubicacionSeleccionada': null,
      };
    }

    final reporte = widget.reporteEditar!;

    return {
      'tipo_reporte': _opcionesTipoReporte.contains(reporte.tipoInsidente)
          ? reporte.tipoInsidente
          : _opcionesTipoReporte.first,
      'titulo': reporte.titulo,
      'ubicacionSeleccionada': {
        'ubicacionTexto': reporte.ubicacionTexto,
        'latitud': reporte.latitud ?? '',
        'longitud': reporte.longitud ?? '',
      },
      'descripcion': reporte.descripcion,
    };
  }

  List<Widget> contenidoFormulario(String textoBoton) {
    return [
      selectorTipoReporte(),

      const SizedBox(height: 18),

      const TextoFormulario(
        nombre: "titulo",
        labelText: "Título del reporte",
        hintText: "Gato perdido en la UDLA",
        keyboardType: TextInputType.text,
        validator: ValidacionesFormularios.obligatorio,
      ),
      const SizedBox(height: 18),
      selectorUbicacionReporte(),
      const SizedBox(height: 18),
      const TextoFormulario(
        nombre: "descripcion",
        labelText: "Descripción del reporte",
        hintText: "El gato se veía todos los días cerca a la cafetería...",
        keyboardType: TextInputType.text,
        validator: ValidacionesFormularios.obligatorio,
      ),
      const SizedBox(height: 18),
      SubirImagen(
        key: _claveSubirImagen,
        modoEdicion: _modoEdicion,
        imagenActualUrl: _modoEdicion ? widget.reporteEditar?.imgUrl : null,
        nombreBucketStorage: 'imagenesMobilUdla',
        onImagenSeleccionada: (urlImagen) {
          setState(() {
            _rutaImagenSeleccionada = urlImagen;
          });
        },
      ),

      const SizedBox(height: 18),

      AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: BotonAzul(
          key: ValueKey<bool>(_cargando),
          text: textoBoton,
          loading: _cargando,
          onPressed: () {
            if (!_cargando) {
              guardarReporte();
            }
          },
        ),
      ),
    ];
  }

  Widget selectorTipoReporte() {
    return FormBuilderField<String>(
      name: 'tipo_reporte',
      initialValue: _modoEdicion
          ? widget.reporteEditar?.tipoInsidente
          : _opcionesTipoReporte.first,
      builder: (FormFieldState<String?> field) {
        final valorActual = field.value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Selecciona un tipo de reporte.',
              style: EstilosReportes.textTipoRerporte,
            ),

            const SizedBox(height: 10),

            SizedBox(
              height: 46,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _opcionesTipoReporte.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final opcion = _opcionesTipoReporte[index];
                  final seleccionado = valorActual == opcion;

                  return AnimatedScale(
                    scale: seleccionado ? 1.04 : 1,
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    child: ChoiceChip(
                      label: Text(opcion),
                      selected: seleccionado,
                      onSelected: _cargando
                          ? null
                          : (_) {
                              field.didChange(opcion);
                              setState(() {});
                            },
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget selectorUbicacionReporte() {
    return FormBuilderField<Map<String, dynamic>>(
      name: 'ubicacionSeleccionada',
      validator: ValidacionesFormularios.ubicacionSeleccionada,
      builder: (FormFieldState<Map<String, dynamic>?> field) {
        final ubicacion = field.value;

        final ubicacionTexto =
            ubicacion?['ubicacionTexto']?.toString().trim() ?? '';
        final latitud = ubicacion?['latitud']?.toString().trim() ?? '';
        final longitud = ubicacion?['longitud']?.toString().trim() ?? '';

        final tieneUbicacion =
            ubicacionTexto.isNotEmpty &&
            latitud.isNotEmpty &&
            longitud.isNotEmpty;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ubicación del reporte',
              style: EstilosReportes.textTipoRerporte,
            ),

            const SizedBox(height: 10),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: field.hasError ? Colors.red : Colors.grey.shade300,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (tieneUbicacion) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on, color: Colors.red),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            ubicacionTexto,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Latitud: $latitud\nLongitud: $longitud',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ] else ...[
                    const Row(
                      children: [
                        Icon(
                          Icons.location_off_outlined,
                          color: Colors.black54,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Aún no has seleccionado una ubicación.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _cargando
                          ? null
                          : () async {
                              final resultado =
                                  await Navigator.push<Map<String, dynamic>>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => SeleccionarUbicacionPage(
                                        ubicacionTextoInicial: ubicacionTexto,
                                        latitudInicial: latitud,
                                        longitudInicial: longitud,
                                      ),
                                    ),
                                  );

                              if (resultado == null) return;

                              field.didChange(resultado);

                              setState(() {});
                            },
                      icon: const Icon(Icons.map_outlined),
                      label: Text(
                        tieneUbicacion
                            ? 'Cambiar ubicación'
                            : 'Seleccionar ubicación',
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (field.hasError) ...[
              const SizedBox(height: 6),
              Text(
                field.errorText ?? '',
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ],
          ],
        );
      },
    );
  }

  Map<String, dynamic>? _obtenerUbicacionDesdeFormulario(
    Map<String, dynamic> valores,
  ) {
    final dato = valores['ubicacionSeleccionada'];

    if (dato is Map) {
      return Map<String, dynamic>.from(dato);
    }

    return null;
  }

  Widget _overlayCarga() {
    final texto = _modoEdicion
        ? 'Actualizando reporte...'
        : 'Creando reporte...';

    return Container(
      color: Colors.black.withOpacity(0.08),
      child: Center(
        child: Container(
          width: 220,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 42,
                height: 42,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),

              const SizedBox(height: 18),

              Text(
                texto,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Espera un momento',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> guardarReporte() async {
    if (_modoEdicion) {
      await actualizarReporte();
    } else {
      await crearReporte();
    }
  }

  Future<void> crearReporte() async {
    if (_cargando) return;

    FocusScope.of(context).unfocus();

    final formularioValido =
        _llaveFormulario.currentState?.saveAndValidate() ?? false;

    if (!formularioValido) {
      MensajeScaffold.mostrarMensaje(context, "Completa todos los campos obligatorios");
      return;
    }

    final usuarioId = Servicesgneraluser().getIdUsuarioActual();

    if (usuarioId == null || usuarioId.trim().isEmpty) {
      MensajeScaffold.mostrarMensaje(context, "No se encontró el usuario actual");
      return;
    }

    final valores = _llaveFormulario.currentState?.value ?? {};

    final ubicacion = _obtenerUbicacionDesdeFormulario(valores);

    if (ubicacion == null) {
      MensajeScaffold.mostrarMensaje(context, "Selecciona la ubicación del reporte");
      return;
    }
    final reporte = ModelsReportes(
      usuarioId: usuarioId,
      tipoInsidente:
          valores['tipo_reporte']?.toString().trim() ??
          _opcionesTipoReporte.first,
      titulo: valores['titulo']?.toString().trim() ?? '',
      ubicacionTexto: ubicacion['ubicacionTexto']?.toString().trim() ?? '',
      latitud: _valorOpcional(ubicacion['latitud']),
      longitud: _valorOpcional(ubicacion['longitud']),
      descripcion: valores['descripcion']?.toString().trim() ?? '',
      imgUrl: _rutaImagenSeleccionada,
    );

    try {
      setState(() {
        _cargando = true;
      });

      final respuesta = await ServiceReportes().crearReporte(reporte);

      if (!mounted) return;

      if (!respuesta) {
        setState(() {
          _cargando = false;
        });

        MensajeScaffold.mostrarMensaje(context, "No se pudo crear el reporte");
        return;
      }

      limpiarFormulario();

      MensajeScaffold.mostrarMensaje(context, "Reporte creado correctamente");
    } catch (e) {
      debugPrint('Error al intentar crear el reporte: $e');

      if (!mounted) return;

      setState(() {
        _cargando = false;
      });

      MensajeScaffold.mostrarMensaje(context, "Error al intentar crear el reporte");
    }
  }

  Future<void> actualizarReporte() async {
    if (_cargando) return;

    FocusScope.of(context).unfocus();

    final reporteActual = widget.reporteEditar;

    if (reporteActual == null) {
      MensajeScaffold.mostrarMensaje(context, "No se encontró el reporte a editar");
      return;
    }

    if (reporteActual.reporteId == null ||
        reporteActual.reporteId!.trim().isEmpty) {
      MensajeScaffold.mostrarMensaje(context, "No se encontró el identificador del reporte");
      return;
    }

    final formularioValido =
        _llaveFormulario.currentState?.saveAndValidate() ?? false;

    if (!formularioValido) {
      MensajeScaffold.mostrarMensaje(context, "Completa todos los campos obligatorios");
      return;
    }

    final valores = _llaveFormulario.currentState?.value ?? {};

    final ubicacion = _obtenerUbicacionDesdeFormulario(valores);
    if (ubicacion == null) {
      MensajeScaffold.mostrarMensaje(context, "Selecciona la ubicación del reporte");
      return;
    }
    final reporteActualizado = ModelsReportes(
      reporteId: reporteActual.reporteId,
      usuarioId: reporteActual.usuarioId,
      tipoInsidente:
          valores['tipo_reporte']?.toString().trim() ??
          reporteActual.tipoInsidente,
      titulo: valores['titulo']?.toString().trim() ?? reporteActual.titulo,
      ubicacionTexto:
          ubicacion['ubicacionTexto']?.toString().trim() ??
          reporteActual.ubicacionTexto,
      latitud: _valorOpcional(ubicacion['latitud']),
      longitud: _valorOpcional(ubicacion['longitud']),
      descripcion:
          valores['descripcion']?.toString().trim() ??
          reporteActual.descripcion,
      imgUrl: _rutaImagenSeleccionada.trim().isEmpty
          ? reporteActual.imgUrl
          : _rutaImagenSeleccionada,
      fechaCreacion: reporteActual.fechaCreacion,
      estado: reporteActual.estado,
    );

    try {
      setState(() {
        _cargando = true;
      });

      final respuesta = await ServiceReportes().actualizarReporte(
        reporteActualizado,
      );

      if (!mounted) return;

      setState(() {
        _cargando = false;
      });

      if (!respuesta) {
        MensajeScaffold.mostrarMensaje(context, "No se pudo actualizar el reporte");
        return;
      }

      MensajeScaffold.mostrarMensaje(context, "Reporte actualizado correctamente");

      Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Error al actualizar el reporte: $e');

      if (!mounted) return;

      setState(() {
        _cargando = false;
      });

      MensajeScaffold.mostrarMensaje(context, "Error al actualizar el reporte");
    }
  }

  String? _valorOpcional(dynamic valor) {
    final texto = valor?.toString().trim() ?? '';

    if (texto.isEmpty) {
      return null;
    }

    return texto;
  }

  void limpiarFormulario() {
    _llaveFormulario.currentState?.reset();

    setState(() {
      _cargando = false;
      _rutaImagenSeleccionada = '';
      _claveSubirImagen = UniqueKey();
    });
  }

}
