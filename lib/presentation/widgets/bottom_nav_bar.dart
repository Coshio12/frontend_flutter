import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:frontend_flutter/features/auth/presentation/providers/auth_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;

  const AppBottomNavBar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    // Calculamos el ancho de la pastilla basado en el número de items
    final double width = MediaQuery.of(context).size.width;
    double itemWidth = (width - 16) / 3; // 16 es el padding horizontal total
    final authProvider = context.read<AuthProvider>();
    final rol = authProvider.rol;

    if (rol == 'supervisor' || rol == 'admin'){
      itemWidth = (width - 16) /4;
    }
    

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.foreground,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Stack( // Usamos Stack para colocar la pastilla detrás
            children: [
              // --- INDICADOR FLOTANTE (LA PASTILLA) ---
              AnimatedPositioned(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeInOutCubic,
                left: currentIndex * itemWidth,
                child: Container(
                  width: itemWidth,
                  height: 48, // Ajustar según el tamaño de tus items
                  decoration: BoxDecoration(
                    color: AppTheme.graphics.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),

              // --- ICONOS DE NAVEGACIÓN ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavItem(
                    icon: Icons.home_outlined,
                    iconActivo: Icons.home,
                    label: 'Dashboard',
                    activo: currentIndex == 0,
                    onTap: () => context.go('/dashboard'),
                  ),
                  _NavItem(
                    icon: Icons.assignment_outlined,
                    iconActivo: Icons.assignment,
                    label: 'Encuestas',
                    activo: currentIndex == 1,
                    onTap: () => context.go('/encuestas'),
                  ),
                  _NavItem(
                    icon: Icons.person_outline,
                    iconActivo: Icons.person,
                    label: 'Perfil',
                    activo: currentIndex == 2,
                    onTap: () => context.go('/perfil'),
                  ),
                  if (rol == 'supervisor' || rol == 'admin')
                  _NavItem(
                    icon: Icons.person_outline,
                    iconActivo: Icons.people,
                    label: 'Usuarios',
                    activo: currentIndex == 3,
                    onTap: () => context.go('/usuarios'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData iconActivo;
  final String   label;
  final bool     activo;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.iconActivo,
    required this.label,
    required this.activo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded( // Importante para que todos midan lo mismo
      child: GestureDetector(
        onTap: () {
          // Tip pro: Añadir vibración sutil al tocar
          HapticFeedback.lightImpact(); 
          onTap();
        },
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: 48,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                activo ? iconActivo : icon,
                color: activo ? AppTheme.graphics : AppTheme.footer,
                size: 24,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: activo ? FontWeight.w700 : FontWeight.w400,
                  color: activo ? AppTheme.graphics : AppTheme.footer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}