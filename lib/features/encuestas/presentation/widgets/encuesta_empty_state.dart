import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';

class EncuestaEmptyState extends StatelessWidget {
  final VoidCallback onNuevaEncuesta;
  const EncuestaEmptyState({super.key, required this.onNuevaEncuesta});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined, size: 72, color: AppTheme.footer),
          const SizedBox(height: 16),
          Text(
            'No hay encuestas registradas',
            style: GoogleFonts.manrope(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.objects,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Toca el botón para crear una nueva encuesta',
            style: GoogleFonts.inter(fontSize: 14, color: AppTheme.footer),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onNuevaEncuesta,
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.graphics,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.add),
            label: Text(
              'Nueva Encuesta',
              style: GoogleFonts.manrope(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}