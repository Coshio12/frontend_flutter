import 'package:flutter/material.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class TarjetaResumen extends StatelessWidget {
  final Map<String, dynamic> encuesta;
  const TarjetaResumen({super.key, required this.encuesta});

  @override
  Widget build(BuildContext context) {
    final fecha = encuesta['created_at'] != null
        ? DateTime.tryParse(encuesta['created_at'])
        : null;
    final clasificacion = encuesta['clasificacion'] as String? ?? '—';
    final estado = encuesta['estado_encuesta'] as String? ?? 'completado';
    final valorIpif = double.tryParse('${encuesta['valor_ipif'] ?? 0}') ?? 0;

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

    DateTime fechaSegura = (fecha ?? DateTime.now()).toLocal();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.foreground,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Fila: fecha + estado
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${fechaSegura.day} de ${meses[fechaSegura.month - 1]} de ${fechaSegura.year} | '
                '${fechaSegura.hour}:${fechaSegura.minute.toString().padLeft(2, '0')}',
                style: GoogleFonts.inter(fontSize: 12, color: AppTheme.footer),
              ),
              EstadoChip(estado: estado),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // Fila: métricas
          Row(
            children: [
              MetricaItem(
                label: 'Valor IPIF',
                valor: valorIpif.toStringAsFixed(2),
                color: AppTheme.graphics,
                grande: true,
              ),
              const SizedBox(width: 16),
              MetricaItem(
                label: 'Clasificación',
                valor: clasificacion.toUpperCase(),
                color: colorClasificacion(clasificacion),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color colorClasificacion(String clasificacion) {
    return switch (clasificacion.toLowerCase()) {
      'adecuadas' => Colors.green,
      'moderadas' => Colors.orange,
      'criticas' => Colors.deepOrange,
      _ => AppTheme.danger,
    };
  }
}

class MetricaItem extends StatelessWidget {
  final String label;
  final String valor;
  final Color color;
  final bool grande;

  const MetricaItem({
    super.key,
    required this.label,
    required this.valor,
    required this.color,
    this.grande = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 10, color: AppTheme.footer),
        ),
        Text(
          valor,
          style: GoogleFonts.inter(
            fontSize: grande ? 40 : 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

class EstadoChip extends StatelessWidget {
  final String estado;
  const EstadoChip({super.key, required this.estado});

  Color get _color => switch (estado) {
    'completado' => AppTheme.letterTitlesDark,
    'sincronizado' => AppTheme.primaryDark,
    _ => AppTheme.lettersDarkComponents,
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
