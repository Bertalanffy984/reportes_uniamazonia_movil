import 'package:flutter/material.dart';

import '../../widgets/widgetsReportes/estilos_reportes.dart';
import '../../models/modelsReportes/models_reportes.dart';
import '../../services/servicesGeneralsUser/servicesGeneralUser.dart';
import '../widgetsReportes/icono_interactivo.dart';

class TarjetaReportes extends StatelessWidget {
  final ModelsReportes reporte;
  final void Function(ModelsReportes reporte)? onEditar;
  final void Function(ModelsReportes reporte)? onEliminar;
  final void Function(ModelsReportes reporte)? onCambiarEstado;
  final bool esAdministrador;
  final bool modoDetalle;

  const TarjetaReportes({
    super.key,
    required this.reporte,
    this.onEditar,
    this.onEliminar,
    this.onCambiarEstado,
    this.esAdministrador = false,
    this.modoDetalle = false,
  });

  @override
  Widget build(BuildContext context) {
    final tarjeta = _tarjetaBase();

    return RepaintBoundary(
      child: Padding(
        padding: modoDetalle
            ? const EdgeInsets.all(16)
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: modoDetalle
            ? tarjeta
            : InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) {
                        return DetalleReportePage(
                          reporte: reporte,
                          onEditar: onEditar,
                          onEliminar: onEliminar,
                          onCambiarEstado: onCambiarEstado,
                          esAdministrador: esAdministrador,
                        );
                      },
                    ),
                  );
                },
                child: tarjeta,
              ),
      ),
    );
  }

  Widget _tarjetaBase() {
    return Card(
      elevation: modoDetalle ? 8 : 4,
      shadowColor: Colors.black.withOpacity(0.12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _imagenReporte(),
          _contenidoPrincipal(),
        ],
      ),
    );
  }

  Widget _contenidoPrincipal() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _encabezadoReporte(),

          const SizedBox(height: 14),

          if (modoDetalle) ...[
            _seccionDescripcion(),
            const SizedBox(height: 16),
          ],

          _seccionInformacion(),

          if (modoDetalle) ...[
            const SizedBox(height: 14),
            _seccionCoordenadas(),
          ],

          if (!modoDetalle) ...[
            const SizedBox(height: 14),
            _indicadorDetalle(),
          ],
        ],
      ),
    );
  }

  bool _esReporteDelUsuarioActual() {
    final idUsuarioActual = Servicesgneraluser().getIdUsuarioActual();

    if (idUsuarioActual == null || idUsuarioActual.trim().isEmpty) {
      return false;
    }

    return reporte.usuarioId?.toString().trim() == idUsuarioActual.trim();
  }

  Widget _imagenReporte() {
    final imgUrl = reporte.imgUrl.trim();

    final puedeMostrarAcciones =
        _esReporteDelUsuarioActual() &&
        (onEditar != null || onEliminar != null);

    return Padding(
      padding: const EdgeInsets.all(10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          width: double.infinity,
          height: modoDetalle ? 270 : 205,
          child: Stack(
            fit: StackFit.expand,
            children: [
              imgUrl.isEmpty ? _imagenVacia() : _imagenDesdeRed(imgUrl),

              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.05),
                        Colors.black.withOpacity(0.28),
                      ],
                    ),
                  ),
                ),
              ),

              Positioned(
                left: 12,
                bottom: 12,
                child: _chipTipoReporteSobreImagen(),
              ),

              if (puedeMostrarAcciones)
                Positioned(
                  top: 12,
                  right: 12,
                  child: _accionesReporte(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imagenDesdeRed(String imgUrl) {
    return Image.network(
      imgUrl,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }

        return Container(
          color: Colors.grey.shade100,
          child: const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.blue,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return _imagenConError();
      },
    );
  }

  Widget _imagenVacia() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.image_not_supported_outlined,
              size: 52,
              color: Colors.grey,
            ),
            SizedBox(height: 8),
            Text(
              'Sin imagen',
              style: TextStyle(
                color: Colors.black45,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagenConError() {
    return Container(
      color: Colors.grey.shade100,
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.broken_image_outlined,
              size: 52,
              color: Colors.grey,
            ),
            SizedBox(height: 8),
            Text(
              'No se pudo cargar la imagen',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chipTipoReporteSobreImagen() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 210),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.58),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.white.withOpacity(0.18),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.category_outlined,
            size: 14,
            color: Colors.white,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              reporte.tipoInsidente,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _accionesReporte() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.45),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withOpacity(0.14),
        ),
      ),
      child: Column(
        children: [
          if (onEditar != null)
            IconoInteractivo(
              icono: Icons.edit_outlined,
              color: Colors.white,
              onTap: () {
                onEditar?.call(reporte);
              },
            ),

          if (onEditar != null && onEliminar != null)
            const SizedBox(height: 8),

          if (onEliminar != null)
            IconoInteractivo(
              icono: Icons.delete_outlined,
              color: const Color(0xFFFF8A80),
              onTap: () {
                onEliminar?.call(reporte);
              },
            ),
        ],
      ),
    );
  }

  Widget _encabezadoReporte() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _iconoPrincipal(),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                reporte.titulo,
                maxLines: modoDetalle ? null : 2,
                overflow: modoDetalle
                    ? TextOverflow.visible
                    : TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF202124),
                  height: 1.18,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                reporte.tipoInsidente,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EstilosReportes.textGrisTarjeta,
              ),
            ],
          ),
        ),

        const SizedBox(width: 10),

        _estadoReporte(),
      ],
    );
  }

  Widget _iconoPrincipal() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(
        Icons.warning_rounded,
        color: Colors.blue,
        size: 25,
      ),
    );
  }

  Widget _estadoReporte() {
    final estado = reporte.estado?.toString().trim();

    final textoEstado = estado == null || estado.isEmpty ? 'Reportado' : estado;

    final contenidoEstado = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      constraints: const BoxConstraints(
        minWidth: 88,
        maxWidth: 126,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: _colorEstado(textoEstado),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: _colorEstado(textoEstado).withOpacity(0.32),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: Text(
              textoEstado,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 11.5,
                color: Colors.black87,
              ),
            ),
          ),

          if (esAdministrador) ...[
            const SizedBox(width: 5),
            const Icon(
              Icons.sync_alt,
              size: 14,
              color: Colors.black54,
            ),
          ],
        ],
      ),
    );

    if (!esAdministrador || onCambiarEstado == null) {
      return contenidoEstado;
    }

    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: () {
        onCambiarEstado?.call(reporte);
      },
      child: contenidoEstado,
    );
  }

  Color _colorEstado(String estado) {
    final estadoNormalizado = estado.toLowerCase();

    if (estadoNormalizado.contains('reportado')) {
      return const Color(0xFFFFD75E);
    }

    if (estadoNormalizado.contains('en proceso')) {
      return const Color(0xFFFFA06A);
    }

    return const Color(0xFF8FE093);
  }

  Widget _seccionDescripcion() {
    final descripcion = reporte.descripcion.trim();

    return _contenedorSuave(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _tituloSeccion(
            icono: Icons.description_outlined,
            titulo: 'Descripción',
          ),

          const SizedBox(height: 8),

          Text(
            descripcion,
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
              color: Color(0xFF333333),
            ),
          ),
        ],
      ),
    );
  }

  Widget _seccionInformacion() {
    final fecha = _textoOpcional(reporte.fechaCreacion) ?? 'Sin fecha';
    final ubicacion = reporte.ubicacionTexto.trim().isEmpty
        ? 'Sin ubicación'
        : reporte.ubicacionTexto.trim();

    return _contenedorSuave(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _tituloSeccion(
            icono: Icons.info_outline,
            titulo: 'Información del reporte',
          ),

          const SizedBox(height: 10),

          _itemInformacion(
            icono: Icons.calendar_month_outlined,
            titulo: 'Fecha',
            texto: fecha,
          ),

          const SizedBox(height: 10),

          _itemInformacion(
            icono: Icons.location_on_outlined,
            titulo: 'Ubicación',
            texto: ubicacion,
          ),
        ],
      ),
    );
  }

  Widget _seccionCoordenadas() {
    final latitud = _textoOpcional(reporte.latitud);
    final longitud = _textoOpcional(reporte.longitud);

    if (latitud == null && longitud == null) {
      return const SizedBox.shrink();
    }

    return _contenedorSuave(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _tituloSeccion(
            icono: Icons.explore_outlined,
            titulo: 'Coordenadas',
          ),

          const SizedBox(height: 10),

          if (latitud != null)
            _itemInformacion(
              icono: Icons.my_location_outlined,
              titulo: 'Latitud',
              texto: latitud,
            ),

          if (latitud != null && longitud != null)
            const SizedBox(height: 10),

          if (longitud != null)
            _itemInformacion(
              icono: Icons.public_outlined,
              titulo: 'Longitud',
              texto: longitud,
            ),
        ],
      ),
    );
  }

  Widget _contenedorSuave({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE8EDF5),
        ),
      ),
      child: child,
    );
  }

  Widget _tituloSeccion({
    required IconData icono,
    required String titulo,
  }) {
    return Row(
      children: [
        Icon(
          icono,
          size: 17,
          color: Colors.blueGrey,
        ),
        const SizedBox(width: 7),
        Text(
          titulo,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13.5,
            color: Color(0xFF263238),
          ),
        ),
      ],
    );
  }

  Widget _itemInformacion({
    required IconData icono,
    required String titulo,
    required String texto,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 31,
          height: 31,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: const Color(0xFFE4E9F0),
            ),
          ),
          child: Icon(
            icono,
            size: 16,
            color: Colors.blueGrey,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Colors.black45,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                texto,
                maxLines: modoDetalle ? null : 2,
                overflow: modoDetalle
                    ? TextOverflow.visible
                    : TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: Colors.black87,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _indicadorDetalle() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.touch_app_outlined,
            size: 16,
            color: Colors.blue.shade600,
          ),
          const SizedBox(width: 6),
          Text(
            'Toca para ver detalle',
            style: TextStyle(
              fontSize: 12.5,
              color: Colors.blue.shade700,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  String? _textoOpcional(Object? valor) {
    final texto = valor?.toString().trim() ?? '';

    if (texto.isEmpty || texto.toLowerCase() == 'null') {
      return null;
    }

    return texto;
  }
}

class DetalleReportePage extends StatelessWidget {
  final ModelsReportes reporte;
  final void Function(ModelsReportes reporte)? onEditar;
  final void Function(ModelsReportes reporte)? onEliminar;
  final void Function(ModelsReportes reporte)? onCambiarEstado;
  final bool esAdministrador;

  const DetalleReportePage({
    super.key,
    required this.reporte,
    this.onEditar,
    this.onEliminar,
    this.onCambiarEstado,
    this.esAdministrador = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const Text('Detalle del reporte'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: TarjetaReportes(
            reporte: reporte,
            onEditar: onEditar,
            onEliminar: onEliminar,
            onCambiarEstado: onCambiarEstado,
            esAdministrador: esAdministrador,
            modoDetalle: true,
          ),
        ),
      ),
    );
  }
}