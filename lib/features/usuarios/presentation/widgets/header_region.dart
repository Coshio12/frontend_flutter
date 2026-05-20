import 'package:flutter/material.dart';
import 'package:frontend_flutter/features/usuarios/presentation/widgets/stat_chip.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class HeaderRegion extends StatelessWidget {
  final String region;
  final String rol;
  final int cantidad;
  const HeaderRegion({
    super.key,
    required this.region,
    required this.rol,
    required this.cantidad,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: AppTheme.gradienteAzul),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 20,
        right: 20,
        bottom: 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'MI EQUIPO',
            style: GoogleFonts.inter(
              fontSize: 10,
              color: Colors.white.withValues(alpha: 0.7),
              fontWeight: FontWeight.w400,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            region,
            style: GoogleFonts.manrope(
              fontSize: 26,
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              StatChip(
                icono: Icons.people_outline,
                texto: '$cantidad usuario${cantidad != 1 ? 's' : ''}',
              ),
              const SizedBox(width: 8),
              StatChip(icono: Icons.shield_outlined, texto: rol.toUpperCase()),
            ],
          ),
        ],
      ),
    );
  }
}