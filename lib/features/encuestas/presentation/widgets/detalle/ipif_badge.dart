import 'package:flutter/material.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class IpifBadge extends StatelessWidget{
  final dynamic valor;
  const IpifBadge({super.key, 
    required this.valor
  });

  Color get _color {
    final v = double.tryParse('$valor') ?? 0;
    if (v >= 75) return Colors.green;
    if (v >= 50) return Colors.orange;
    if (v >= 25) return Colors.deepOrange;
    return AppTheme.danger;
  }

  @override
  Widget build(BuildContext context) {
    final v = double.tryParse('$valor') ?? 0;
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: _color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _color.withValues(alpha: 0.4)),
        ),
        child: Text(
          'IPIF ${v.toStringAsFixed(2)}',
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: _color,
          ),
        ),
      ),
    );
  }
}