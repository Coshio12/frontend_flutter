import 'package:flutter/material.dart';
import 'package:frontend_flutter/features/encuestas/presentation/widgets/formulario_encuesta_widgets.dart';
import 'package:frontend_flutter/features/encuestas/presentation/widgets/mapa_ubicacion_widget.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class PasoDatosPersonales extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nombreController;
  final TextEditingController apellidoController;
  final TextEditingController ciController;
  final VoidCallback onSiguiente;

  // Callback opcional para recibir la ubicación seleccionada
  final void Function(double lat, double lng, String direccion)?
  onUbicacionCambiada;

  const PasoDatosPersonales({
    super.key,
    required this.formKey,
    required this.nombreController,
    required this.apellidoController,
    required this.ciController,
    required this.onSiguiente,
    this.onUbicacionCambiada,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: 24 + bottomPadding,
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTitulo(),
            const SizedBox(height: 24),

            CustomFormField(
              controller: nombreController,
              label: 'Nombres',
              icon: Icons.person_2_outlined,
              capitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            CustomFormField(
              controller: apellidoController,
              label: 'Apellidos',
              icon: Icons.person_2_outlined,
              capitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            CustomFormField(
              controller: ciController,
              label: 'Carnet de Identidad',
              icon: Icons.badge_outlined,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),

            // ── Mapa de ubicación ─────────────────────────────
            MapaUbicacionWidget(onUbicacionCambiada: onUbicacionCambiada),

            const SizedBox(height: 32),
            BotonSiguiente(onPressed: onSiguiente),
          ],
        ),
      ),
    );
  }

  Widget _buildTitulo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PASO 1 DE 2',
          style: GoogleFonts.inter(
            fontSize: 10,
            color: AppTheme.mayusc,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Información Personal',
          style: GoogleFonts.manrope(
            fontSize: 24,
            color: AppTheme.objects,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
