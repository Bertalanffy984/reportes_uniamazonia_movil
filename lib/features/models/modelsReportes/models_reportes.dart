class ModelsReportes {
  final String? reporteId;
  final String? usuarioId;
  final String tipoInsidente;
  final String titulo;
  final String ubicacionTexto;
  final String? latitud;
  final String? longitud;
  final String descripcion;
  final String imgUrl;
  final String? fechaCreacion;
  final String? estado;

  ModelsReportes({
    this.reporteId,
    required this.usuarioId,
    required this.tipoInsidente,
    required this.titulo,
    required this.ubicacionTexto,
    this.latitud,
    this.longitud,
    required this.descripcion,
    required this.imgUrl,
    this.fechaCreacion,
    this.estado,
  });

  factory ModelsReportes.fromJson(Map<String, dynamic> json) {
    return ModelsReportes(
      reporteId: json['reporteId']?.toString(),
      usuarioId: json['usuarioId']?.toString(),
      tipoInsidente: json['tipoInsidente']?.toString() ?? '',
      titulo: json['titulo']?.toString() ?? '',
      ubicacionTexto: json['ubicacionTexto']?.toString() ?? '',
      latitud: json['latitud']?.toString(),
      longitud: json['longitud']?.toString(),
      descripcion: json['descripcion']?.toString() ?? '',
      imgUrl: json['imgUrl']?.toString() ?? '',
      fechaCreacion: json['fechaCreacion']?.toString(),
      estado: json['estado']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'usuarioId': usuarioId,
      'tipoInsidente': tipoInsidente,
      'titulo': titulo,
      'ubicacionTexto': ubicacionTexto,
      'latitud': latitud,
      'longitud': longitud,
      'descripcion': descripcion,
      'imgUrl': imgUrl,
    };
  }

  Map<String, dynamic> toJsonActualizar() {
    return {
      'tipoInsidente': tipoInsidente,
      'titulo': titulo,
      'ubicacionTexto': ubicacionTexto,
      'latitud': latitud,
      'longitud': longitud,
      'descripcion': descripcion,
    };
  }

  ModelsReportes copyWith({
    String? reporteId,
    String? usuarioId,
    String? tipoInsidente,
    String? titulo,
    String? ubicacionTexto,
    String? latitud,
    String? longitud,
    String? descripcion,
    String? imgUrl,
    String? fechaCreacion,
    String? estado,
  }) {
    return ModelsReportes(
      reporteId: reporteId ?? this.reporteId,
      usuarioId: usuarioId ?? this.usuarioId,
      tipoInsidente: tipoInsidente ?? this.tipoInsidente,
      titulo: titulo ?? this.titulo,
      ubicacionTexto: ubicacionTexto ?? this.ubicacionTexto,
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
      descripcion: descripcion ?? this.descripcion,
      imgUrl: imgUrl ?? this.imgUrl,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      estado: estado ?? this.estado,
    );
  }
}