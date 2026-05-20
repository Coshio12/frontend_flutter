import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'dart:ui' as ui;

class MapaEncuestas extends StatelessWidget {
  final List<Map<String, dynamic>> ubicaciones;

  const MapaEncuestas({super.key, required this.ubicaciones});

  Color _colorPorClasificacion(String? clf) => switch (clf) {
    'adecuadas' => Colors.green,
    'moderadas' => Colors.orange,
    'criticas'  => Colors.deepOrange,
    'bajas'     => AppTheme.danger,
    _           => AppTheme.graphics,
  };

  LatLng get _centro {
    if (ubicaciones.isEmpty) return const LatLng(-16.5, -68.15);
    double sumLat = 0, sumLng = 0;
    for (final u in ubicaciones) {
      sumLat += double.tryParse('${u['latitud']}')  ?? 0;
      sumLng += double.tryParse('${u['longitud']}') ?? 0;
    }
    return LatLng(
      sumLat / ubicaciones.length,
      sumLng / ubicaciones.length,
    );
  }

  @override
  Widget build(BuildContext context) {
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
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                Icon(Icons.map_outlined, color: AppTheme.graphics, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Ubicaciones de Encuestas',
                  style: GoogleFonts.manrope(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.dashboardLetters,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.graphics.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${ubicaciones.length} pts',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppTheme.graphics,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Mapa
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(16),
            ),
            child: SizedBox(
              height: 280,
              child: ubicaciones.isEmpty
                  ? _SinUbicaciones()
                  : FlutterMap(
                      options: MapOptions(
                        initialCenter: _centro,
                        initialZoom:   ubicaciones.length == 1 ? 18 : 15,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName:
                              'com.example.frontend_flutter',
                        ),
                        MarkerLayer(
                          markers: ubicaciones.map((e) {
                            final lat = double.tryParse('${e['latitud']}')  ?? 0;
                            final lng = double.tryParse('${e['longitud']}') ?? 0;
                            final clf = e['clasificacion'] as String?;
                            final color = _colorPorClasificacion(clf);
                            final ipif  = double.tryParse(
                                    '${e['valor_ipif'] ?? ''}')
                                ?.toStringAsFixed(1) ??
                                '?';

                            return Marker(
                              point:  LatLng(lat, lng),
                              width:  48,
                              height: 56,
                              child: _PinEncuesta(
                                color: color,
                                ipif:  ipif,
                              ),
                            );
                          }).toList(),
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

class _PinEncuesta extends StatelessWidget {
  final Color  color;
  final String ipif;

  const _PinEncuesta({required this.color, required this.ipif});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.4),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            ipif,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        // Punta del pin
        CustomPaint(
          size: const Size(10, 6),
          painter: _PinTail(color: color),
        ),
      ],
    );
  }
}

class _PinTail extends CustomPainter {
  final Color color;
  const _PinTail({required this.color});

  @override
  void paint(ui.Canvas canvas, ui.Size size) {
    canvas.drawPath(
      ui.Path()
        ..moveTo(0, 0)
        ..lineTo(size.width / 2, size.height)
        ..lineTo(size.width, 0)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

class _SinUbicaciones extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.background,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off_outlined,
                color: AppTheme.footer, size: 40),
            const SizedBox(height: 12),
            Text(
              'Sin ubicaciones registradas',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppTheme.footer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}