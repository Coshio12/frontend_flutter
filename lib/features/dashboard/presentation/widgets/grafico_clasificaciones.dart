import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';

class GraficoClasificaciones extends StatelessWidget {
  final int adecuadas;
  final int moderadas;
  final int criticas;
  final int bajas;

  const GraficoClasificaciones({
    super.key,
    required this.adecuadas,
    required this.moderadas,
    required this.criticas,
    required this.bajas,
  });

  int get _total => adecuadas + moderadas + criticas + bajas;

  @override
  Widget build(BuildContext context) {
    if (_total == 0) return const SizedBox.shrink();

    final items = [
      _ClasifItem('ADECUADAS',  adecuadas, Colors.green),
      _ClasifItem('MODERADAS',  moderadas, Colors.orange),
      _ClasifItem('CRITICAS',   criticas,  Colors.deepOrange),
      _ClasifItem('BAJAS',      bajas,     AppTheme.danger),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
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
          Text(
            'Clasificación IPIF',
            style: GoogleFonts.manrope(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppTheme.dashboardLetters,
            ),
          ),
          const SizedBox(height: 16),

          // Barra proporcional
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 12,
              child: Row(
                children: items
                    .where((i) => i.valor > 0)
                    .map((i) => Flexible(
                          flex: i.valor,
                          child: Container(color: i.color),
                        ))
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Leyenda
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: item.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.label,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppTheme.footer,
                      ),
                    ),
                  ),
                  Text(
                    '${item.valor}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: item.color,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${(_total > 0 ? item.valor / _total * 100 : 0).toStringAsFixed(0)}%',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppTheme.footer,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClasifItem {
  final String label;
  final int    valor;
  final Color  color;
  const _ClasifItem(this.label, this.valor, this.color);
}