import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:frontend_flutter/features/auth/presentation/providers/auth_provider.dart';
import 'encuesta_estado_badge.dart';
import 'encuesta_metrica_chip.dart';

class EncuestaCard extends StatefulWidget {
  final Map<String, dynamic> encuesta;
  const EncuestaCard({super.key, required this.encuesta});

  @override
  State<EncuestaCard> createState() => _EncuestaCardState();
}

class _EncuestaCardState extends State<EncuestaCard> {
  bool _expandida = false;

  String _extraerNombreCreador(Map? usuarioMap) {
    if (usuarioMap == null) return 'S/N';

    // Intenta cada clave en orden de prioridad
    final candidatos = [
      usuarioMap['nombre'],
      usuarioMap['nombres'],
      usuarioMap['nombre_usuario'],
      usuarioMap['primer_nombre'],
      usuarioMap['name'],
      usuarioMap['username'],
    ];

    for (final c in candidatos) {
      final valor = c?.toString().trim() ?? '';
      if (valor.isNotEmpty) return valor;
    }

    // Último recurso: combina nombre + apellido si existen
    final nombre = usuarioMap['nombre']?.toString().trim() ?? '';
    final apellido =
        (usuarioMap['apellido'] ?? usuarioMap['apellidos'] ?? '')
            .toString()
            .trim();
    final completo = '$nombre $apellido'.trim();
    return completo.isNotEmpty ? completo : 'S/N';

  }

  String _extraerRegionCreador(Map? usuarioMap) {
    if (usuarioMap == null || usuarioMap['region'] == null) return 'Sin Región';
    
    final regionMap = usuarioMap['region'];
    if (regionMap is Map) {
      final nombreRegion = regionMap['nombre_region'] ?? regionMap['nombre'] ?? regionMap['name'];
      if (nombreRegion != null && nombreRegion.toString().trim().isNotEmpty) {
        return nombreRegion.toString().trim();
      }
    }
    return 'Sin Región';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final rolUsuarioLogueado = authProvider.rol;
    final idUsuarioLogueado =
        (authProvider.usuario?['id_usuario'] ?? authProvider.usuario?['id'])
            ?.toString();

    final encuesta = widget.encuesta;
    final estado = encuesta['estado_encuesta'] as String? ?? 'pendiente';
    final esLocal = encuesta['_es_local'] == true;

    final fecha = encuesta['created_at'] != null
        ? DateTime.tryParse(encuesta['created_at'])
        : null;
    final valorIpif = encuesta['valor_ipif'];

    final usuarioMap =
        encuesta['usuario'] is Map ? encuesta['usuario'] as Map : null;

    final idCreadorEncuesta =
        (usuarioMap?['id_usuario'] ??
                usuarioMap?['id'] ??
                encuesta['id_usuario'])
            ?.toString();

    final esDueno =
        (idUsuarioLogueado != null &&
            idCreadorEncuesta != null &&
            idUsuarioLogueado == idCreadorEncuesta) ||
        (idCreadorEncuesta == null &&
            rolUsuarioLogueado.contains('encuestador'));

    // FIX: usa el helper que prueba múltiples campos del backend
    final nombreCreador = _extraerNombreCreador(usuarioMap);

    final regionEncuestador = _extraerRegionCreador(usuarioMap);

    final puedeEditar = esLocal ||
        rolUsuarioLogueado.toLowerCase().contains('admin') ||
        esDueno;

    final dimensiones = (encuesta['dimensiones'] as List<dynamic>?)
            ?.map((d) => Map<String, dynamic>.from(d))
            .toList() ??
        [];

    const meses = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
    ];
    final fechaSegura = (fecha ?? DateTime.now()).toLocal();

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.foreground,
        borderRadius: BorderRadius.circular(12),
        border: esLocal
            ? Border.all(color: Colors.orange.withValues(alpha: 0.4), width: 1.5)
            : null,
        boxShadow: [
          BoxShadow(
            color: AppTheme.backgroudDark.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Fecha + estado ──────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${fechaSegura.day} de ${meses[fechaSegura.month - 1]} '
                  'de ${fechaSegura.year} | '
                  '${fechaSegura.hour}:'
                  '${fechaSegura.minute.toString().padLeft(2, '0')}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppTheme.footer,
                  ),
                ),
                EncuestaEstadoBadge(estado: estado),
              ],
            ),
            const Divider(height: 14),

            // Etiqueta del encuestador visible para supervisores
            if (rolUsuarioLogueado.toLowerCase().contains('supervisor') ||
                rolUsuarioLogueado.toLowerCase().contains('admin')) ...[
              Text(
                'Encuestador: $nombreCreador',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: AppTheme.graphics,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
            ],

            //Region de la encuesta
            Row(
              children: [
                Icon(
                  Icons.location_on_sharp,
                  color: AppTheme.graphics,
                  size: 13,
                ),
                const SizedBox(width: 2,),
                Expanded(
                  child: Text(
                    'Region: $regionEncuestador',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppTheme.graphics,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4,),

            // ── Nombre ──────────────────────────────────────
            Text(
              '${encuesta['nombre_encuestado'] ?? ''}\n'
              '${encuesta['apellido_encuestado'] ?? ''}',
              style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppTheme.objects,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'CI: ${encuesta['ci_encuestado'] ?? ''}',
              style: GoogleFonts.inter(fontSize: 12, color: AppTheme.footer),
            ),
            const Divider(height: 12),

            // ── IPIF + botón revisar ─────────────────────────
            Row(
              children: [
                if (esLocal)
                  Row(
                    children: [
                      const Icon(Icons.cloud_off, color: Colors.orange, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        'Pendiente de sincronización',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.orange.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  )
                else if (valorIpif != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'VALOR IPIF',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          color: AppTheme.footer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      EncuestaMetricaChip(
                        label: 'IPIF',
                        valor: double.tryParse('$valorIpif')
                                ?.toStringAsFixed(2) ??
                            '$valorIpif',
                        color: AppTheme.graphics,
                      ),
                    ],
                  ),
                const Spacer(),
                if (puedeEditar ||
                    rolUsuarioLogueado.toLowerCase().contains('supervisor'))
                  ElevatedButton(
                    onPressed: () =>
                        context.push('/encuestas/detalle', extra: encuesta),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.graphics,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                    child: Text(
                      'Revisar\nEncuesta',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
              ],
            ),

            // ── Dimensiones (solo si hay datos y no es local) ─
            if (!esLocal && dimensiones.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 8),

              GestureDetector(
                onTap: () => setState(() => _expandida = !_expandida),
                child: Row(
                  children: [
                    Icon(Icons.bar_chart, size: 16, color: AppTheme.graphics),
                    const SizedBox(width: 6),
                    Text(
                      'IPIF por dimensión',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.graphics,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      _expandida
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AppTheme.graphics,
                      size: 18,
                    ),
                  ],
                ),
              ),

              AnimatedSize(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                child: _expandida
                    ? Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Column(
                          children: dimensiones
                              .map((d) => _FilaDimension(dimension: d))
                              .toList(),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Fila de cada dimensión ────────────────────────────────────────
class _FilaDimension extends StatelessWidget {
  final Map<String, dynamic> dimension;
  const _FilaDimension({required this.dimension});

  Color _colorPorcentaje(double pct) {
    if (pct >= 75) return Colors.green;
    if (pct >= 50) return Colors.orange;
    if (pct >= 25) return Colors.deepOrange;
    return AppTheme.danger;
  }

  @override
  Widget build(BuildContext context) {
    final nombre = dimension['nombre_dimension'] as String? ?? '';
    final pesoMax =
        double.tryParse('${dimension['peso_maximo'] ?? 0}') ?? 0;
    final obtenido =
        double.tryParse('${dimension['puntaje_obtenido'] ?? 0}') ?? 0;
    final porcentaje =
        double.tryParse('${dimension['porcentaje'] ?? 0}') ?? 0;
    final color = _colorPorcentaje(porcentaje);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  nombre,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppTheme.objects,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${obtenido.toStringAsFixed(2)} / ${pesoMax.toStringAsFixed(2)}',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  color: AppTheme.footer,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${porcentaje.toStringAsFixed(0)}%',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: porcentaje / 100,
              minHeight: 5,
              backgroundColor: color.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}