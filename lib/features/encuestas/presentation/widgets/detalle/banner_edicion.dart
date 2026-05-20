import 'package:flutter/material.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class BannerEdicion extends StatelessWidget {
  const BannerEdicion({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.graphics.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: AppTheme.graphics.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.edit_outlined, color: AppTheme.graphics, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Toca cualquier respuesta para editarla',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppTheme.graphics,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BannerCambiosPendientes extends StatelessWidget {
  const BannerCambiosPendientes({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: Colors.amber, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Tienes cambios sin guardar. Presiona "Guardar" para aplicarlos.',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.amber.shade800,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}