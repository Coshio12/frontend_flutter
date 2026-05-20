import 'package:frontend_flutter/core/services/secure_storage_service.dart';

/// Modelo liviano que representa un permiso tal como llega del backend.
class Permiso {
  final String recurso;
  final String accion;

  const Permiso({required this.recurso, required this.accion});

  factory Permiso.fromMap(Map<String, dynamic> map) => Permiso(
        recurso: map['recurso'] as String,
        accion: map['accion'] as String,
      );
}

/// Servicio singleton que expone los permisos del usuario autenticado.
///
/// Flutter no hace consultas al backend para evaluar permisos: usa la lista
/// que el backend incluyó en la respuesta de login y que quedó guardada en
/// SecureStorage. El backend sigue siendo la fuente de verdad; si el usuario
/// intenta una acción no permitida el guard de NestJS la rechaza igual.
class PermissionService {
  static final PermissionService _instance = PermissionService._internal();
  factory PermissionService() => _instance;
  PermissionService._internal();

  final _storage = SecureStorageService();

  // Cache en memoria para no leer storage en cada widget build
  List<Permiso>? _permisos;
  String? _nombreRol;
  Map<String, dynamic>? _region;

  /// Carga los permisos desde SecureStorage.
  /// Llámalo una vez después del login y una vez al arrancar la app
  /// (por si el usuario ya tenía sesión).
  Future<void> cargar() async {
    final user = await _storage.getUser();
    if (user == null) {
      _permisos  = [];
      _nombreRol = null;
      _region    = null;
      return;
    }

    final rol = user['rol'] as Map<String, dynamic>?;
    _nombreRol = rol?['nombre_rol'] as String?;
    _region    = user['region'] as Map<String, dynamic>?;

    final rawPermisos = rol?['permisos'] as List<dynamic>? ?? [];
    _permisos = rawPermisos
        .map((p) => Permiso.fromMap(p as Map<String, dynamic>))
        .toList();
  }

  /// Limpia el cache al hacer logout.
  void limpiar() {
    _permisos  = null;
    _nombreRol = null;
    _region    = null;
  }

  // ── Consultas ─────────────────────────────────────────────────────────────

  /// Devuelve true si el usuario tiene el permiso [accion] sobre [recurso].
  bool puede(String recurso, String accion) {
    if (_permisos == null) return false;
    return _permisos!.any(
      (p) => p.recurso == recurso && p.accion == accion,
    );
  }

  /// Devuelve true si el usuario tiene AL MENOS UNO de los permisos listados.
  bool puedeAlguno(List<({String recurso, String accion})> lista) =>
      lista.any((p) => puede(p.recurso, p.accion));

  /// Nombre del rol (ej: 'administrador', 'encuestador').
  String? get nombreRol => _nombreRol;

  /// Región asignada al usuario (puede ser null si es admin global).
  Map<String, dynamic>? get region => _region;

  /// Acceso directo a la lista completa de permisos.
  List<Permiso> get permisos => List.unmodifiable(_permisos ?? []);
}