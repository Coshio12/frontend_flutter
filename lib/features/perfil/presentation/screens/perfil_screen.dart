import 'package:flutter/material.dart';
import 'package:frontend_flutter/features/perfil/presentation/widgets/informacion.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:frontend_flutter/features/auth/presentation/providers/auth_provider.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:frontend_flutter/presentation/widgets/app_drawer.dart';
import 'package:frontend_flutter/presentation/widgets/bottom_nav_bar.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Future<void> _cerrarSesion() async {
    // Diálogo de confirmación
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Cerrar sesión',
          style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
        ),
        content: Text(
          '¿Estás seguro de que quieres cerrar sesión?',
          style: GoogleFonts.inter(fontSize: 14, color: AppTheme.footer),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Cancelar',
              style: TextStyle(color: AppTheme.footer),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.danger,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    if (confirmar == true && mounted) {
      await context.read<AuthProvider>().cerrarSesion();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        final usuario = auth.usuario;
        final nombre = usuario?['nombre_usuario'] as String? ?? 'Usuario';
        final email = usuario?['email_usuario'] as String? ?? '';
        final foto = usuario?['foto'] as String?;
        final rol = auth.rol.toUpperCase();
        final region = (usuario?['region'] as Map?)?['nombre_region']
            as String? ?? 'Sin region';

        return Scaffold(
          key:                  _scaffoldKey,
          backgroundColor:      AppTheme.background,
          drawer:               const AppDrawer(),
          bottomNavigationBar:  const AppBottomNavBar(currentIndex: 2),

          appBar: AppBar(
            backgroundColor:       AppTheme.foreground,
            automaticallyImplyLeading: false,
            leading: IconButton(
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              icon: const Icon(
                Icons.dehaze,
                color: AppTheme.footerLight,
                size: 28,
              ),
            ),
            title: const Text(
              'Mi Perfil',
              style: TextStyle(color: AppTheme.footerLight),
            ),
          ),

          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [

                  // ── Avatar ──────────────────────────────────────
                  const SizedBox(height: 16),
                  Center(
                    child: Stack(
                      children: [
                        Container(
                          width:  100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppTheme.graphics.withValues(alpha: 0.3),
                              width: 3,
                            ),
                          ),
                          child: ClipOval(
                            child: foto != null && foto.isNotEmpty
                                ? Image.network(
                                    foto,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        AvatarFallback(nombre: nombre),
                                  )
                                : AvatarFallback(nombre: nombre),
                          ),
                        ),
                        // Badge del rol
                        Positioned(
                          bottom: 0,
                          right:  0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color:        AppTheme.graphics,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: AppTheme.background, width: 2),
                            ),
                            child: Text(
                              rol.toUpperCase(),
                              style: GoogleFonts.inter(
                                fontSize:   10,
                                color:      Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Nombre ───────────────────────────────────────
                  Text(
                    nombre.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.manrope(
                      fontSize:   22,
                      fontWeight: FontWeight.w700,
                      color:      AppTheme.dashboardLetters,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ── Tarjeta de información ───────────────────────
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color:        AppTheme.foreground,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color:      Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset:     const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        FilaInfo(
                          icono:  Icons.person_outline,
                          label:  'Nombre de completo',
                          valor:  nombre.toUpperCase(),
                          esPrimero: true,
                        ),
                        const Divider(height: 1, indent: 56),
                        FilaInfo(
                          icono: Icons.email_outlined,
                          label: 'Correo electrónico',
                          valor: email,
                        ),
                        const Divider(height: 1, indent: 56),
                        FilaInfo(
                          icono:  Icons.shield_outlined,
                          label:  'Rol',
                          valor:  rol.toUpperCase(),
                          esUltimo: true,
                        ),
                        const Divider(height: 1, indent: 56,),
                        FilaInfo(
                          icono: Icons.location_pin, 
                          label: 'Región', 
                          valor: region.toUpperCase(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ── Botón cerrar sesión ──────────────────────────
                  SizedBox(
                    width:  double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: _cerrarSesion,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.danger,
                        side: BorderSide(
                            color: AppTheme.danger.withValues(alpha: 0.5)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.logout, size: 20),
                      label: Text(
                        'Cerrar sesión',
                        style: GoogleFonts.manrope(
                          fontSize:   15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
