import 'package:flutter/material.dart';
import 'package:frontend_flutter/features/encuestas/presentation/widgets/detalle/botones.dart';
import 'package:frontend_flutter/features/models/pregunta_model.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class SeccionDimension extends StatefulWidget {
  final String nombre;
  final List<PreguntaModel> preguntas;
  final Map<int, bool> respuestas;
  final Function(int, bool) onCambio;

  const SeccionDimension({
    super.key,
    required this.nombre,
    required this.preguntas,
    required this.respuestas,
    required this.onCambio,
  });

  @override
  State<SeccionDimension> createState() => SeccionDimensionState();
}

class SeccionDimensionState extends State<SeccionDimension> {
  bool _expandida = true;

  // Calcula cuántas respuestas son "sí" vs "no" en esta dimensión
  (int si, int no) get _conteo {
    int si = 0, no = 0;
    for (final p in widget.preguntas) {
      final r = widget.respuestas[p.idPregunta];
      if (r == true) si++;
      if (r == false) no++;
    }
    return (si, no);
  }

  @override
  Widget build(BuildContext context) {
    final (si, no) = _conteo;
    final total = widget.preguntas.length;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      decoration: BoxDecoration(
        color: AppTheme.foreground,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Cabecera de dimensión ──────────────────────────
          InkWell(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            onTap: () => setState(() => _expandida = !_expandida),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.graphics.withValues(alpha: 0.08),
                borderRadius: _expandida
                    ? const BorderRadius.vertical(top: Radius.circular(14))
                    : BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.category_outlined,
                    size: 18,
                    color: AppTheme.graphics,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.nombre,
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.graphics,
                      ),
                    ),
                  ),
                  // Mini estadística
                  MiniConteo(si: si, no: no, total: total),
                  const SizedBox(width: 8),
                  Icon(
                    _expandida
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppTheme.graphics,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),

          // ── Lista de preguntas (colapsable) ───────────────
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            child: _expandida
                ? Column(
                    children: widget.preguntas.map((p) {
                      return FilaPregunta(
                        pregunta: p,
                        respuesta: widget.respuestas[p.idPregunta],
                        onCambio: widget.onCambio,
                      );
                    }).toList(),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class MiniConteo extends StatelessWidget {
  final int si, no, total;
  const MiniConteo({
    super.key,
    required this.si,
    required this.no,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (si > 0) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '$si ✓',
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.green,
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
        if (no > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '$no ✗',
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.red,
              ),
            ),
          ),
      ],
    );
  }
}

class FilaPregunta extends StatelessWidget {
  final PreguntaModel pregunta;
  final bool? respuesta;
  final Function(int, bool) onCambio;

  const FilaPregunta({
    super.key,
    required this.pregunta,
    required this.respuesta,
    required this.onCambio,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFEEF2F7), width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Texto de la pregunta
          Text(
            pregunta.pregunta,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppTheme.objects,
            ),
          ),
          const SizedBox(height: 10),

          // Botones SÍ / NO
          Row(
            children: [
              BotonRespuesta(
                label: pregunta.labelVerdadero,
                seleccionado: respuesta == true,
                color: Colors.green,
                onTap: () {
                  debugPrint(
                    '👉 CLICK EN SÍ - Pregunta ID: ${pregunta.idPregunta}',
                  );
                  onCambio(pregunta.idPregunta, true);
                },
              ),
              const SizedBox(width: 10),
              BotonRespuesta(
                label: pregunta.labelFalso,
                seleccionado: respuesta == false,
                color: Colors.red,
                onTap: () {
                  debugPrint(
                    '👉 CLICK EN NO - Pregunta ID: ${pregunta.idPregunta}',
                  );
                  onCambio(pregunta.idPregunta, false);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
