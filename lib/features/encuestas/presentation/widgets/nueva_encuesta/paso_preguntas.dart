import 'package:flutter/material.dart';
import 'package:frontend_flutter/features/encuestas/presentation/provider/encuesta_provider.dart';
import 'package:frontend_flutter/features/models/pregunta_model.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';

class PasoPreguntas extends StatelessWidget {
  final EncuestaProvider provider;
  final VoidCallback onGuardar;

  const PasoPreguntas({
    super.key,
    required this.provider,
    required this.onGuardar,
  });

  @override
  Widget build(BuildContext context) {
    final dimensiones = provider.preguntasPorDimension;
    final respondidas = provider.respuestasActuales.length;
    final total = provider.preguntas.length;

    return Column(
      children: [
        // 1. Widget del Contador de Progreso
        _ProgresoEncuesta(respondidas: respondidas, total: total, todasRespondidas: provider.todasRespondidas),

        // 2. Lista de preguntas
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            itemCount: dimensiones.length,
            itemBuilder: (context, i) {
              final nombre = dimensiones.keys.elementAt(i);
              final preguntas = dimensiones[nombre]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  // 3. Widget de Cabecera de Dimensión
                  _CabeceraDimension(nombre: nombre, pesoTotal: preguntas.first.pesoItem * preguntas.length),
                  const SizedBox(height: 8),

                  // Las preguntas se mantienen con el widget que ya tenías
                  ...preguntas.map(
                    (p) => _PreguntaItem(
                      pregunta: p,
                      respuesta: provider.respuestasActuales[p.idPregunta],
                      onRespuesta: (valor) => provider.responder(p.idPregunta, valor),
                    ),
                  ),
                ],
              );
            },
          ),
        ),

        // 4. Widget del Botón de Guardado
        _BotonGuardar(
          habilitado: provider.todasRespondidas,
          onPressed: onGuardar,
        ),
      ],
    );
  }
}

class _ProgresoEncuesta extends StatelessWidget {
  final int respondidas;
  final int total;
  final bool todasRespondidas;

  const _ProgresoEncuesta({required this.respondidas, required this.total, required this.todasRespondidas});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('PASO 2 DE 2', style: GoogleFonts.inter(fontSize: 10, color: AppTheme.mayusc, letterSpacing: 1.2)),
          Text(
            '$respondidas / $total respondidas',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: todasRespondidas ? Colors.green : AppTheme.footer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _CabeceraDimension extends StatelessWidget {
  final String nombre;
  final double pesoTotal;

  const _CabeceraDimension({required this.nombre, required this.pesoTotal});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.graphics.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.category_outlined, size: 16, color: AppTheme.graphics),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              nombre,
              style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.graphics),
            ),
          ),
          Text(
            'Peso: ${pesoTotal.toStringAsFixed(2)}',
            style: GoogleFonts.inter(fontSize: 11, color: AppTheme.graphics),
          ),
        ],
      ),
    );
  }
}

class _BotonGuardar extends StatelessWidget {
  final bool habilitado;
  final VoidCallback onPressed;

  const _BotonGuardar({required this.habilitado, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton.icon(
          onPressed: habilitado ? onPressed : null,
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.graphics,
            disabledBackgroundColor: AppTheme.graphics.withValues(alpha: 0.3),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          icon: const Icon(Icons.save_outlined),
          label: Text(
            habilitado ? 'Guardar Encuesta' : 'Responde todas las preguntas',
            style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}

/// --- WIDGET PARA CADA PREGUNTA INDIVIDUAL ---
class _PreguntaItem extends StatelessWidget {
  final PreguntaModel pregunta; 
  final bool? respuesta;
  final Function(bool) onRespuesta; 

  const _PreguntaItem({
    required this.pregunta,
    required this.respuesta,
    required this.onRespuesta,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              pregunta.pregunta,
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.objects,
              ),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                // Botón para "SÍ" (true)
                _OpcionBinaria(
                  label: pregunta.labelVerdadero,
                  seleccionado: respuesta == true,
                  onTap: () => onRespuesta(true),
                  color: Colors.green,
                ),
                const SizedBox(width: 12),
                // Botón para "NO" (false)
                _OpcionBinaria(
                  label: pregunta.labelFalso,
                  seleccionado: respuesta == false,
                  onTap: () => onRespuesta(false),
                  color: Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OpcionBinaria extends StatelessWidget {
  final String label;
  final bool seleccionado;
  final VoidCallback onTap;
  final Color color;

  const _OpcionBinaria({
    required this.label,
    required this.seleccionado,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: seleccionado ? color.withValues(alpha: 0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: seleccionado ? color : Colors.grey.shade300,
            ),
          ),
          child: Center(child: Text(label)),
        ),
      ),
    );
  }
}