import 'package:flutter/material.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class FilaInfo extends StatelessWidget {
  final IconData icono;
  final String   label;
  final String   valor;
  final bool     esPrimero;
  final bool     esUltimo;

  const FilaInfo({super.key, 
    required this.icono,
    required this.label,
    required this.valor,
    this.esPrimero = false,
    this.esUltimo  = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left:   16,
        right:  16,
        top:    esPrimero ? 16 : 12,
        bottom: esUltimo  ? 16 : 12,
      ),
      child: Row(
        children: [
          Container(
            width:  40,
            height: 40,
            decoration: BoxDecoration(
              color:        AppTheme.graphics.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icono, color: AppTheme.graphics, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color:    AppTheme.footer,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  valor.isEmpty ? '—' : valor,
                  style: GoogleFonts.inter(
                    fontSize:   14,
                    fontWeight: FontWeight.w600,
                    color:      AppTheme.objects,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AvatarFallback extends StatelessWidget {
  final String nombre;
  const AvatarFallback({super.key, required this.nombre});

  @override
  Widget build(BuildContext context) {
    final inicial = nombre.isNotEmpty ? nombre[0].toUpperCase() : 'U';
    return Container(
      color: AppTheme.graphics.withValues(alpha: 0.15),
      child: Center(
        child: Text(
          inicial,
          style: GoogleFonts.manrope(
            fontSize:   38,
            fontWeight: FontWeight.w800,
            color:      AppTheme.graphics,
          ),
        ),
      ),
    );
  }
}