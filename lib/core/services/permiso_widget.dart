import 'package:flutter/widgets.dart';
import 'permission_service.dart';

/// Widget que muestra [child] solo si el usuario tiene el permiso indicado.
///
/// Uso:
/// ```dart
/// PermisoWidget(
///   recurso: 'encuesta',
///   accion:  'crear',
///   child: ElevatedButton(onPressed: ..., child: Text('Nueva encuesta')),
/// )
/// ```
class PermisoWidget extends StatelessWidget {
  const PermisoWidget({
    super.key,
    required this.recurso,
    required this.accion,
    required this.child,
    this.fallback,
  });

  final String recurso;
  final String accion;

  /// Widget mostrado cuando el usuario SÍ tiene permiso.
  final Widget child;

  /// Widget opcional mostrado cuando NO tiene permiso (por defecto: nada).
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final tiene = PermissionService().puede(recurso, accion);
    if (tiene) return child;
    return fallback ?? const SizedBox.shrink();
  }
}

/// Igual que [PermisoWidget] pero acepta una lista de permisos alternativos
/// (muestra el widget si el usuario tiene AL MENOS UNO).
class PermisoAnyWidget extends StatelessWidget {
  const PermisoAnyWidget({
    super.key,
    required this.permisos,
    required this.child,
    this.fallback,
  });

  final List<({String recurso, String accion})> permisos;
  final Widget child;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final tiene = PermissionService().puedeAlguno(permisos);
    if (tiene) return child;
    return fallback ?? const SizedBox.shrink();
  }
}