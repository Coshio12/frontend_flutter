import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';

class ListaRecientes extends StatelessWidget {
  final List<Map<String, dynamic>> encuestas;

  const ListaRecientes({super.key, required this.encuestas});

  Color _colorIpif(double v) {
    if (v >= 75) return Colors.green;
    if (v >= 50) return Colors.orange;
    if (v >= 25) return Colors.deepOrange;
    return AppTheme.danger;
  }

  @override
  Widget build(BuildContext context) {
    if (encuestas.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.foreground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Encuestas Recientes',
              style: GoogleFonts.manrope(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.dashboardLetters,
              ),
            ),
          ),
          ...encuestas.asMap().entries.map((entry) {
            final i = entry.key;
            final e = entry.value;
            final ipif = double.tryParse('${e['valor_ipif'] ?? ''}') ?? 0;
            final fecha = e['created_at'] != null
                ? DateTime.tryParse(e['created_at'])
                : null;
            final isLast = i == encuestas.length - 1;
            const meses = [
              'enero',
              'febrero',
              'marzo',
              'abril',
              'mayo',
              'junio',
              'julio',
              'agosto',
              'septiembre',
              'octubre',
              'noviembre',
              'diciembre',
            ];
            final fechaSegura = (fecha ?? DateTime.now()).toLocal();

            return Container(
              decoration: BoxDecoration(
                border: !isLast
                    ? const Border(
                        bottom: BorderSide(color: Color(0xFFEEF2F7), width: 1),
                      )
                    : null,
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: _colorIpif(ipif).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      ipif.toStringAsFixed(0),
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: _colorIpif(ipif),
                      ),
                    ),
                  ),
                ),
                title: Text(
                  '${e['nombre_encuestado'] ?? ''} '
                  '${e['apellido_encuestado'] ?? ''}',
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.objects,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  fecha != null
                      ? '${fechaSegura.day} de ${meses[fechaSegura.month - 1]} del ${fechaSegura.year}'
                      : 'CI: ${e['ci_encuestado'] ?? ''}',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppTheme.footer,
                  ),
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _colorIpif(ipif).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    e['clasificacion'].toString().toUpperCase(),
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: _colorIpif(ipif),
                    ),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
