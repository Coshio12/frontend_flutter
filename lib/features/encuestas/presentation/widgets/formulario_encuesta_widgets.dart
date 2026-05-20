import 'package:flutter/material.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomFormField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final TextCapitalization capitalization;

  const CustomFormField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.capitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context){
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
    );
  }
}

class GpsIndicator extends StatelessWidget{
  const GpsIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.graphics.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppTheme.graphics.withValues(alpha: 0.2),
        )
      ),
      child: Row(
        children: [
          Icon(
            Icons.location_on_outlined,
            color: AppTheme.graphics,
            size: 20,
          ),
          const SizedBox(width: 8,),
          Expanded(
            child: Text(
              'La ubicacion GPS se captura al guarddar',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppTheme.graphics,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class BotonSiguiente extends StatelessWidget{
  final VoidCallback onPressed;
  final String texto;

  const BotonSiguiente({
    super.key,
    required this.onPressed,
    this.texto = 'Siguiente - Responder Preguntas',
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton.icon(
        onPressed: onPressed, 
        style: FilledButton.styleFrom(
          backgroundColor: AppTheme.graphics,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)
          ),
        ),
        icon: const Icon(Icons.arrow_forward),
        label: Text(
          texto,
          style: GoogleFonts.manrope(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}