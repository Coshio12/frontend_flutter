import 'package:flutter/material.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class EncuestaEstadoBadge extends StatelessWidget {
  final String estado;
  const EncuestaEstadoBadge({super.key, required this.estado});

  Color get _color => switch (estado) {
    'completado'   => AppTheme.letterTitlesDark,
    'sincronizado' => AppTheme.primaryDark,
    _              => AppTheme.lettersDarkComponents,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        estado.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _color,
        ),
      ),
    );
  }
}