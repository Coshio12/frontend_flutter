import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';

class UsuarioCard extends StatelessWidget {
  final Map<String, dynamic> usuario;
  final List<Map<String, dynamic>> roles;
  final Function(String) onCambiarEstado;
  final Function(int) onCambiarRol;
  final String rolUsuarioLogueado;

  const UsuarioCard({
    super.key,
    required this.usuario,
    required this.rolUsuarioLogueado,
    required this.roles,
    required this.onCambiarEstado,
    required this.onCambiarRol,
  });

  @override
  // En usuario_card.dart
  Widget build(BuildContext context) {
    // USO SEGURO: Si rol es null, usamos un mapa vacío para evitar el crash
    final rolActual = usuario['rol'] as Map<String, dynamic>? ?? {};
    final regionActual = usuario['region'] as Map<String, dynamic>? ?? {};
    final estado = usuario['estado_usuario']?.toString() ?? 'inactivo';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            SizedBox(height: 8,),
            _buildEstadoChip(estado),
            ListTile(
              contentPadding: const EdgeInsets.all(10),
              leading: CircleAvatar(
                radius: 25,
                backgroundColor: AppTheme.background,
                backgroundImage:
                    usuario['foto'] != null &&
                        usuario['foto'].toString().isNotEmpty
                    ? NetworkImage(usuario['foto'])
                    : null,
                child:
                    usuario['foto'] == null ||
                        usuario['foto'].toString().isEmpty
                    ? const Icon(Icons.person, color: AppTheme.footer)
                    : null,
              ),
              title: Text(
                usuario['nombre_usuario']?.toString().toUpperCase() ??
                    'SIN NOMBRE',
                style: GoogleFonts.manrope(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppTheme.graphics,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    usuario['email_usuario']?.toString() ?? '',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppTheme.footer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Cambiado ! por ? para evitar error en Admins
                  Text(
                    'Región: ${regionActual['nombre_region'] ?? 'ADMINISTRACIÓN GLOBAL'}',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.graphics,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildRolSelector(context, rolActual),
                  _buildAcciones(context, estado),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEstadoChip(String estado) {
    final esActivo = estado == 'activo';
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 10, top: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: esActivo
                  ? Colors.green.withValues(alpha: 0.1)
                  : AppTheme.danger.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              estado.toUpperCase(),
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: esActivo ? Colors.green : AppTheme.danger,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRolSelector(
    BuildContext context,
    Map<String, dynamic> rolActual,
  ) {
    List<Map<String, dynamic>> rolesVisibles = roles;

    if (rolUsuarioLogueado == 'supervisor') {
      rolesVisibles = roles
          .where(
            (r) =>
                r['nombre_rol'] == 'encuestador' ||
                r['nombre_rol'] == 'usuario',
          )
          .toList();
    }
    if (rolUsuarioLogueado == 'admin') {
      rolesVisibles = roles
        .where(
          (r) =>
            r['nombre_rol'] == 'encuestador' ||
            r['nombre_rol'] == 'usuario' ||
            r['nombre_rol'] == 'supervisor',
        ).toList();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.primaryDark,
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        // Usamos esto para limpiar el diseño
        child: DropdownButton<int>(
          value: rolesVisibles.any((r) => r['id_rol'] == rolActual['id_rol'])
              ? rolActual['id_rol'] as int?
              : null,
          alignment: AlignmentGeometry.center,
          icon: const Icon(
            Icons.arrow_drop_down,
            size: 20,
            color: Colors.white,
          ), // Icono blanco
          style: GoogleFonts.inter(
            fontSize: 13,
            color: Colors
                .white, // <--- Color del texto seleccionado (botón cerrado)
            fontWeight: FontWeight.w600,
          ),
          dropdownColor:AppTheme.primaryDark, // Fondo del menú al abrirse
          borderRadius: BorderRadius.circular(12),
          elevation: 4,
          menuMaxHeight: 220,
          onChanged: (nuevoRolId) {
            if (nuevoRolId != null) onCambiarRol(nuevoRolId);
          },
          items: rolesVisibles.map((r) {
            return DropdownMenuItem<int>(
              alignment: AlignmentGeometry.center,
              value: r['id_rol'] as int,
              child: Text(
                r['nombre_rol'].toString().toUpperCase(),
                style: GoogleFonts.inter(
                  color: Colors
                      .white, // <--- Color del texto dentro de las opciones
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildAcciones(BuildContext context, String estado) {
    final esActivo = estado == 'activo';
    final texto = esActivo ? 'SUSPENDER' : 'ACTIVAR';
    final color = esActivo ? AppTheme.danger : Colors.green;

    return TextButton.icon(
      onPressed: () => onCambiarEstado(esActivo ? 'suspendido' : 'activo'),
      icon: Icon(
        esActivo ? Icons.block_flipped : Icons.check_circle_outline,
        color: color,
        size: 30,
      ),
      label: Text(
        texto,
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        backgroundColor: color.withValues(
          alpha: 0.1,
        ), // Fondo sutil del mismo color
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
