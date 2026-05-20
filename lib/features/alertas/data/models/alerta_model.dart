// lib/features/alertas/data/models/alerta_model.dart

class AlertaModel {
  final int idAlerta;
  final String nivel;
  final String mensaje;
  final bool visto;
  final bool notificado;
  final String? notificadoPor;
  final DateTime? notificadoAt;
  final DateTime createdAt;

  final String idEncuesta;
  final String nombreEncuestado;
  final String apellidoEncuestado;
  final double? valorIpif;
  final String? clasificacion;

  final String? nombreUsuario;
  final String? nombreRegion;

  const AlertaModel({
    required this.idAlerta,
    required this.nivel,
    required this.mensaje,
    required this.visto,
    required this.notificado,
    this.notificadoPor,
    this.notificadoAt,
    required this.createdAt,
    required this.idEncuesta,
    required this.nombreEncuestado,
    required this.apellidoEncuestado,
    this.valorIpif,
    this.clasificacion,
    this.nombreUsuario,
    this.nombreRegion,
  });

  factory AlertaModel.fromJson(Map<String, dynamic> json) {
    return AlertaModel(
      // Raw SQL queries devuelven números como String en algunos drivers
      idAlerta: int.tryParse(json['id_alerta'].toString()) ?? 0,

      nivel: json['nivel']?.toString() ?? 'adecuadas',
      mensaje: json['mensaje']?.toString() ?? '',

      // PostgreSQL raw queries devuelven bool como bool nativo o String
      visto: _parseBool(json['visto']),
      notificado: _parseBool(json['notificado']),

      notificadoPor: json['notificado_por']?.toString(),
      notificadoAt: json['notificado_at'] != null
          ? DateTime.tryParse(json['notificado_at'].toString())
          : null,
      createdAt:
          DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now(),

      idEncuesta: json['id_encuesta']?.toString() ?? '',
      nombreEncuestado: json['nombre_encuestado']?.toString() ?? '',
      apellidoEncuestado: json['apellido_encuestado']?.toString() ?? '',

      // valor_ipif puede venir como String, int o double desde raw SQL
      valorIpif: json['valor_ipif'] != null
          ? double.tryParse(json['valor_ipif'].toString())
          : null,

      clasificacion: json['clasificacion']?.toString(),
      nombreUsuario: json['nombre_usuario']?.toString(),
      nombreRegion: json['nombre_region']?.toString(),
    );
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is String) return value.toLowerCase() == 'true';
    if (value is int) return value != 0;
    return false;
  }
}