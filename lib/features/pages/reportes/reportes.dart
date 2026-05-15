import 'package:flutter/material.dart';
import '../../models/modelsReportes/models_reportes.dart';
import '../../pages/creacionReportes/creacion_reportes.dart';
import '../../widgets/widgetsReportes/tarjeta_reportes.dart';

import '../../widgets/widgetsGenerales/contenido_app_bar.dart';
import '../../widgets/widgetsReportes/buscar_reportes.dart';
import '../../widgets/widgetsGenerales/barra_inferior_navegacion.dart';

import '../../widgets/widgetsReportes/dialogo_confirmar_eliminar_reporte.dart';

import '../../services/servicesReportes/service_reportes.dart';
import '../../services/servicesGeneralsUser/servicesGeneralUser.dart';
import '../../services/serviceNotificaciones/service_notificaciones.dart';

import '../../widgets/widgetsNotificaciones/notificaciones.dart';
import '../../utils/utilsMensajes/mensaje_scaffold.dart';

import '../../widgets/widgetsReportes/filtrar_reportes_estados.dart';

class Reportes extends StatefulWidget {
  const Reportes({super.key});

  @override
  State<Reportes> createState() => _ReportesState();
}

class _ReportesState extends State<Reportes> {
  List<ModelsReportes> _reportesOriginales = [];
  List<ModelsReportes> _reportesFiltrados = [];
  String _estadoSeleccionado = 'Todos';

  bool cargandoReportes = true;
  bool procesandoAccion = false;
  bool _esAdministrador = false;

  String _textoBusqueda = '';

  @override
  void initState() {
    super.initState();
    cargarDatosIniciales();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [ContenidoAppBar()]),
        actions: const [Notificaciones()],
      ),

      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                BuscarReportes().barraBusqueda(
                  onChanged: filtrarReportesPorTitulo,
                ),
                FiltrarReportesEstados(
                  estadoSeleccionado: _estadoSeleccionado,
                  onEstadoSeleccionado: filtrarReportesPorEstado,
                ),
                Expanded(
                  child: cargandoReportes
                      ? const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.blue,
                          ),
                        )
                      : _contenidoReportes(),
                ),
              ],
            ),

            if (procesandoAccion) _overlayProcesando(),
          ],
        ),
      ),

      bottomNavigationBar: BarraInferiorNavegacion(indiceInicial: 1),
    );
  }

  Widget _contenidoReportes() {
    if (_reportesOriginales.isEmpty) {
      return const Center(
        child: Text('No hay reportes registrados', textAlign: TextAlign.center),
      );
    }

    if (_reportesFiltrados.isEmpty && _textoBusqueda.trim().isNotEmpty) {
      return const Center(
        child: Text(
          'No se encontraron reportes con ese título',
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _reportesFiltrados.length,
      itemBuilder: (context, index) {
        final ModelsReportes reporteIndividual = _reportesFiltrados[index];
        return TarjetaReportes(
          reporte: reporteIndividual,
          esAdministrador: _esAdministrador,
          onEditar: abrirDialogoEditarReporte,
          onEliminar: abrirDialogoEliminarReporte,
          onCambiarEstado: cambiarEstadoReporte,
        );
      },
    );
  }

  String obtenerSiguienteEstado(String? estadoActual) {
    final estado = estadoActual?.trim().toLowerCase() ?? '';

    if (estado.isEmpty || estado == 'reportado') {
      return 'En proceso';
    }

    if (estado == 'en proceso') {
      return 'Terminado';
    }

    return 'Reportado';
  }

  Future<void> cambiarEstadoReporte(ModelsReportes reporte) async {
    if (!_esAdministrador) {
      MensajeScaffold.mostrarMensaje(
        context,
        'No tienes permiso para cambiar el estado',
      );
      return;
    }

    final reporteId = reporte.reporteId;

    if (reporteId == null || reporteId.trim().isEmpty) {
      MensajeScaffold.mostrarMensaje(
        context,
        'No se encontró el identificador del reporte',
      );
      return;
    }

    final nuevoEstado = obtenerSiguienteEstado(reporte.estado);

    try {
      setState(() {
        procesandoAccion = true;
      });

      final respuesta = await ServiceReportes().actualizarEstadoReporte(
        reporteId: reporteId,
        nuevoEstado: nuevoEstado,
      );

      if (!mounted) return;

      if (!respuesta) {
        setState(() {
          procesandoAccion = false;
        });

        MensajeScaffold.mostrarMensaje(
          context,
          'No se pudo actualizar el estado del reporte',
        );
        return;
      }

      final notificacionCreada = await ServiceNotificaciones()
          .crearNotificacionCambioEstado(
            reporteId: reporteId,
            tituloReporte: reporte.titulo,
            nuevoEstado: nuevoEstado,
          );

      if (!notificacionCreada) {
        debugPrint('El estado cambió, pero no se pudo crear la notificación.');
      }

      await cargarReportes();

      if (!mounted) return;

      setState(() {
        procesandoAccion = false;
      });

      MensajeScaffold.mostrarMensaje(
        context,
        'Estado actualizado a: $nuevoEstado',
      );
    } catch (e) {
      debugPrint('Error cambiando estado del reporte: $e');

      if (!mounted) return;

      setState(() {
        procesandoAccion = false;
      });

      MensajeScaffold.mostrarMensaje(
        context,
        'Error al cambiar el estado del reporte',
      );
    }
  }

  Widget _overlayProcesando() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.08),
        child: const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 22, vertical: 18),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 14),
                  Text('Procesando...'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> cargarReportes() async {
    try {
      final reportes = await ServiceReportes().obtenerListaReportes();

      if (!mounted) return;

      setState(() {
        _reportesOriginales = reportes;
        aplicarFiltros();
        cargandoReportes = false;
      });
    } catch (e) {
      debugPrint('Error cargando reportes: $e');

      if (!mounted) return;

      setState(() {
        cargandoReportes = false;
      });

      MensajeScaffold.mostrarMensaje(context, 'Error al cargar los reportes');
    }
  }

  void filtrarReportesPorTitulo(String textoBusqueda) {
    setState(() {
      _textoBusqueda = textoBusqueda;
      aplicarFiltros();
    });
  }

  void filtrarReportesPorEstado(String estado) {
    setState(() {
      _estadoSeleccionado = estado;
      aplicarFiltros();
    });
  }

  void aplicarFiltros() {
    final texto = _textoBusqueda.trim().toLowerCase();
    final estadoFiltro = _estadoSeleccionado.trim().toLowerCase();

    _reportesFiltrados = _reportesOriginales.where((reporte) {
      final tituloReporte = reporte.titulo.trim().toLowerCase();

      final estadoReporte =
          reporte.estado?.toString().trim().toLowerCase().isEmpty == false
          ? reporte.estado!.toString().trim().toLowerCase()
          : 'reportado';

      final cumpleBusqueda = texto.isEmpty || tituloReporte.contains(texto);

      final cumpleEstado =
          estadoFiltro == 'todos' || estadoReporte == estadoFiltro;

      return cumpleBusqueda && cumpleEstado;
    }).toList();
  }

  Future<void> abrirDialogoEditarReporte(ModelsReportes reporte) async {
    final actualizado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) {
          return CreacionReportes(reporteEditar: reporte);
        },
      ),
    );

    if (actualizado == true) {
      await cargarReportes();
    }
  }

  Future<void> abrirDialogoEliminarReporte(ModelsReportes reporte) async {
    final confirmar = await DialogoConfirmarEliminarReporte.mostrar(
      context,
      reporte,
    );

    if (!confirmar) {
      return;
    }

    try {
      setState(() {
        procesandoAccion = true;
      });

      final respuesta = await ServiceReportes().eliminarReporte(reporte);

      if (!mounted) return;

      if (!respuesta) {
        setState(() {
          procesandoAccion = false;
        });

        MensajeScaffold.mostrarMensaje(
          context,
          'No se pudo eliminar el reporte',
        );
        return;
      }

      eliminarReporteDeLista(reporte);

      setState(() {
        procesandoAccion = false;
      });

      MensajeScaffold.mostrarMensaje(
        context,
        'Reporte eliminado correctamente',
      );
    } catch (e) {
      debugPrint('Error eliminando reporte: $e');

      if (!mounted) return;

      setState(() {
        procesandoAccion = false;
      });

      MensajeScaffold.mostrarMensaje(context, 'Error al eliminar el reporte');
    }
  }

  void actualizarReporteEnLista(ModelsReportes reporteEditado) {
    _reportesOriginales = _reportesOriginales.map((reporte) {
      if (reporte.reporteId == reporteEditado.reporteId) {
        return reporteEditado;
      }

      return reporte;
    }).toList();

    filtrarReportesPorTitulo(_textoBusqueda);
  }

  void eliminarReporteDeLista(ModelsReportes reporteEliminado) {
    _reportesOriginales = _reportesOriginales.where((reporte) {
      return reporte.reporteId != reporteEliminado.reporteId;
    }).toList();

    filtrarReportesPorTitulo(_textoBusqueda);
  }

  Future<void> cargarDatosIniciales() async {
    try {
      final esAdmin = await Servicesgneraluser().esAdministrador();
      final reportes = await ServiceReportes().obtenerListaReportes();

      if (!mounted) return;

      setState(() {
        _esAdministrador = esAdmin;
        _reportesOriginales = reportes;
        aplicarFiltros();
        cargandoReportes = false;
      });
    } catch (e) {
      debugPrint('Error cargando datos iniciales: $e');

      if (!mounted) return;

      setState(() {
        cargandoReportes = false;
      });

      MensajeScaffold.mostrarMensaje(context, 'Error al cargar los reportes');
    }
  }
}
