import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:frontend_flutter/features/auth/presentation/providers/auth_provider.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final authProvider = context.read<AuthProvider>();
    final rol = authProvider.rol;
    final usuario = authProvider.usuario;

    return Drawer(
      child: Column(
        children: [
          // ── Header con info del usuario ──────────────────────────
          Container(
            width: double.infinity,
            color: AppTheme.background,
            padding: EdgeInsets.only(
              top: topPadding + 16,
              left: 20,
              right: 20,
              bottom: 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        'assets/icons/aldeas_logo.svg',
                        width: 120,
                        height: 120,
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Text(
                          'ALDEAS\nINFANTILES SOS\nBOLIVIA',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.letters,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                if (usuario != null) ...[
                  Text(
                    usuario['nombre_usuario'] ?? 'Usuario',
                    style: const TextStyle(
                      color: AppTheme.footerLight,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    usuario['email_usuario'] ?? '',
                    style: const TextStyle(color: AppTheme.graphics, fontSize: 13),
                  ),
                ],
              ],
            ),
          ),

          // ── Items de navegación ───────────────────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                const Divider(),
                _DrawerItem(
                  icon: Icons.home_outlined,
                  title: 'Dashboard Inicial',
                  onTap: () {
                    Navigator.pop(context);
                    context.go('/dashboard');
                  },
                ),
                _DrawerItem(
                  icon: Icons.list_alt,
                  title: 'Mis Encuestas',
                  onTap: () {
                    Navigator.pop(context);
                    context.go('/encuestas');
                  },
                ),
                _DrawerItem(
                  icon: Icons.person_2_outlined,
                  title: 'Perfil',
                  onTap: () {
                    Navigator.pop(context);
                    context.go('/perfil');
                  },
                ),
                if (rol == 'supervisor' || rol == 'admin')
                _DrawerItem(
                  icon: Icons.manage_accounts_outlined,
                  title: 'Gestion de Usuarios',
                  iconColor: Colors.red,
                  onTap: () async {
                    Navigator.pop(context);
                    context.go('/usuarios');
                  },
                ),
                const Divider(),
                _DrawerItem(
                  icon: Icons.logout,
                  title: 'Cerrar Sesión',
                  iconColor: Colors.red,
                  onTap: () async {
                    Navigator.pop(context);
                    await authProvider.cerrarSesion();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? iconColor;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? AppTheme.letters),
      title: Text(title),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      horizontalTitleGap: 8,
    );
  }
}


