import 'package:flutter/material.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class EncuestaMetricaChip extends StatelessWidget {
  final String label;
  final String valor;
  final Color  color;
  final bool   soloLabel;

  const EncuestaMetricaChip({
    super.key,
    required this.label,
    required this.valor,
    required this.color,
    this.soloLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Text(
        valor,
        style: GoogleFonts.inter(
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: AppTheme.metrica,
        ),
      ),
    );
  }
}