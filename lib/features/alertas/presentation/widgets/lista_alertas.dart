import 'package:flutter/material.dart';
import 'package:frontend_flutter/features/alertas/data/models/alerta_model.dart';
import 'package:frontend_flutter/features/alertas/presentation/widgets/tarjeta_alerta.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class ListaAlertas extends StatelessWidget {
  final List<AlertaModel> alertas;
  final String emptyMessage;
  final IconData emptyIcon;
  final ModoTarjeta modo;

  const ListaAlertas({
    super.key,
    required this.alertas,
    required this.emptyMessage,
    required this.emptyIcon,
    required this.modo,
  });

  @override
  Widget build(BuildContext context) {
    if (alertas.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(emptyIcon, size: 52, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(
              emptyMessage,
              style: GoogleFonts.inter(fontSize: 14, color: AppTheme.footer),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: alertas.length,
      itemBuilder: (context, i) => TarjetaAlerta(
        alerta: alertas[i],
        modo: modo,
      ),
    );
  }
}