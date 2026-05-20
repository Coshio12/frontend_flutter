import 'package:flutter/material.dart';
import 'package:frontend_flutter/features/usuarios/presentation/providers/usuarios_provider.dart';
import 'package:frontend_flutter/features/usuarios/presentation/widgets/usuario_card.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

Widget buildListaFiltrada(
  UsuariosProvider provider,
  String rolUsuario,
  String searchText,
) {
  final usuariosFiltrados = provider.usuarios.where((u) {
    final nombre = (u['nombre_usuaio'] ?? '').toString().toLowerCase();
    final correo = (u['email_usuario'] ?? '').toString().toLowerCase();
    return searchText.isEmpty ||
        nombre.contains(searchText) ||
        correo.contains(searchText);
  }).toList();

  if (usuariosFiltrados.isEmpty) {
    return const SliverFillRemaining(
      hasScrollBody: false,
      child: _EstadoVacio(),
    );
  }

  return SliverPadding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
    sliver: SliverList(
      delegate: SliverChildBuilderDelegate((_, i) {
        final u = usuariosFiltrados[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: UsuarioCard(
            usuario: u,
            rolUsuarioLogueado: rolUsuario,
            roles: provider.roles,
            onCambiarEstado: (estado) =>
                provider.cambiarEstado(u['id_usuario'].toString(), estado),
            onCambiarRol: (idRol) =>
                provider.cambiarRol(u['id_usuario'].toString(), idRol),
          ),
        );
      }, childCount: usuariosFiltrados.length),
    ),
  );
}

class _EstadoVacio extends StatelessWidget {
  const _EstadoVacio();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 64, color: AppTheme.footer),
          const SizedBox(height: 16),
          Text(
            'NO HAY USUARIOS EN TU REGION',
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.objects,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'LOS USUARIOS QUE SE REGISTREN EN\nTU REGION APARECERAN AQUI',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 13, color: AppTheme.footer),
          ),
        ],
      ),
    );
  }
}
