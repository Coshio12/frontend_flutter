import 'package:flutter/material.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class BotonRespuesta extends StatelessWidget {
  final String label;
  final bool seleccionado;
  final Color color;
  final VoidCallback onTap;
  const BotonRespuesta({
    super.key,
    required this.label,
    required this.seleccionado,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: seleccionado
                ? color.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: seleccionado ? color : Colors.grey.shade300,
              width: seleccionado ? 1.5 : 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: seleccionado
                    ? FontWeight.w700
                    : FontWeight.w400,
                color: seleccionado ? color : AppTheme.footer,
              ),
            ),
          ),
        ),
      ),
    );
  }
}


class BarraGuardar extends StatelessWidget {
  final bool isSaving;
  final VoidCallback onGuardar;

  const BarraGuardar(
      {super.key, required this.isSaving, required this.onGuardar});

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.only(left:  16, top:  12, right:  16, bottom:  24 + bottomPadding),
      decoration: BoxDecoration(
        color: AppTheme.foreground,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: FilledButton.icon(
          onPressed: isSaving ? null : onGuardar,
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.graphics,
            disabledBackgroundColor:
                AppTheme.graphics.withValues(alpha: 0.4),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
          icon: isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : const Icon(Icons.save_outlined),
          label: Text(
            isSaving ? 'Guardando...' : 'Guardar cambios',
            style: GoogleFonts.manrope(
                fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
