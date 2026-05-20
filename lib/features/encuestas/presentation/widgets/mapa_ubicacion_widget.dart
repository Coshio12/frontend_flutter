import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';

class MapaUbicacionWidget extends StatefulWidget {
  final void Function(double lat, double lng, String direccion)?
      onUbicacionCambiada;

  const MapaUbicacionWidget({super.key, this.onUbicacionCambiada});

  @override
  State<MapaUbicacionWidget> createState() => _MapaUbicacionWidgetState();
}

class _MapaUbicacionWidgetState extends State<MapaUbicacionWidget> {
  LatLng? _posicion;
  String _direccion = 'Obteniendo ubicación...';
  double _latitud = 0;
  double _longitud = 0;
  bool _cargando = true;
  bool _errorGps = false;

  @override
  void initState() {
    super.initState();
    _obtenerUbicacion();
  }

  Future<void> _obtenerUbicacion() async {
    if (!mounted) return;
    setState(() {
      _cargando = true;
      _errorGps = false;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!mounted) return;

      if (!serviceEnabled) {
        setState(() {
          _cargando = false;
          _errorGps = true;
          _direccion = 'GPS desactivado';
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (!mounted) return;

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (!mounted) return;
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          _cargando = false;
          _errorGps = true;
          _direccion = 'Permiso de ubicación denegado';
        });
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (!mounted) return;

      setState(() {
        _posicion = LatLng(pos.latitude, pos.longitude);
        _latitud = pos.latitude;
        _longitud = pos.longitude;
        _cargando = false;
      });

      await _obtenerDireccion(_posicion!);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _errorGps = true;
        _direccion = 'Error al obtener ubicación';
      });
    }
  }

  Future<void> _obtenerDireccion(LatLng punto) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        punto.latitude,
        punto.longitude,
      );
      if (!mounted) return;

      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final partes = [
          if (p.street?.isNotEmpty == true) p.street,
          if (p.subLocality?.isNotEmpty == true) p.subLocality,
          if (p.locality?.isNotEmpty == true) p.locality,
        ];
        final dir = partes.isNotEmpty
            ? partes.join(', ')
            : '${punto.latitude.toStringAsFixed(5)}, '
                '${punto.longitude.toStringAsFixed(5)}';

        if (!mounted) return;
        setState(() => _direccion = dir);
        widget.onUbicacionCambiada?.call(_latitud, _longitud, dir);
      }
    } catch (_) {
      if (!mounted) return;
      final dir = '${punto.latitude.toStringAsFixed(5)}, '
          '${punto.longitude.toStringAsFixed(5)}';
      setState(() => _direccion = dir);
      widget.onUbicacionCambiada?.call(_latitud, _longitud, dir);
    }
  }

  /// Abre el mapa en pantalla completa (como un diálogo) donde el usuario
  /// puede mover el pin libremente. Al confirmar, devuelve la posición elegida.
  Future<void> _abrirMapaCompleto() async {
    if (_posicion == null) return;

    // Cierra el teclado si estaba abierto antes de abrir el mapa
    FocusManager.instance.primaryFocus?.unfocus();

    final resultado = await showModalBottomSheet<LatLng>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _MapaBottomSheet(posicionInicial: _posicion!),
    );

    if (resultado != null && mounted) {
      setState(() {
        _posicion = resultado;
        _latitud = resultado.latitude;
        _longitud = resultado.longitude;
        _direccion = 'Obteniendo dirección...';
      });
      await _obtenerDireccion(resultado);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'UBICACIÓN GPS',
          style: GoogleFonts.inter(
            fontSize: 10,
            color: AppTheme.mayusc,
            fontWeight: FontWeight.w300,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),

        // ── Vista compacta: NO contiene FlutterMap directamente ──
        // Usa AbsorbPointer + GestureDetector para que el toque
        // abra el mapa en un modal, sin robar el foco del formulario.
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 140,
            child: _errorGps
                ? _ErrorGps(onReintentar: _obtenerUbicacion)
                : _cargando || _posicion == null
                    ? _CargandoMapa()
                    : _MiniMapa(
                        posicion: _posicion!,
                        onTap: _abrirMapaCompleto,
                      ),
          ),
        ),

        const SizedBox(height: 8),

        if (!_errorGps && !_cargando && _posicion != null)
          _InfoUbicacion(
            latitud: _latitud,
            longitud: _longitud,
            direccion: _direccion,
            onEditar: _abrirMapaCompleto,
          ),
      ],
    );
  }
}

// ── Mini mapa de solo lectura (no captura scroll ni foco) ─────────
// Renderiza el mapa con interactividad completamente desactivada.
// Un GestureDetector superpuesto captura el tap para abrir el modal.
class _MiniMapa extends StatelessWidget {
  final LatLng posicion;
  final VoidCallback onTap;

  const _MiniMapa({required this.posicion, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Mapa sin ninguna interacción habilitada
        FlutterMap(
          options: MapOptions(
            initialCenter: posicion,
            initialZoom: 16,
            // Desactiva TODOS los gestos del mapa para que no
            // interfieran con el teclado ni el scroll del formulario
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.none,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.frontend_flutter',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: posicion,
                  width: 48,
                  height: 48,
                  child: const _PinMarcador(),
                ),
              ],
            ),
          ],
        ),

        // Overlay transparente que captura el tap y abre el modal
        // sin que el mapa robe ningún gesto del formulario
        Positioned.fill(
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Container(
              alignment: Alignment.topCenter,
              padding: const EdgeInsets.only(top: 10),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.edit_location_alt_outlined,
                        color: Colors.white, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      'Tocar para ajustar ubicación',
                      style: GoogleFonts.inter(
                          fontSize: 11, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Modal de mapa completo ────────────────────────────────────────
class _MapaBottomSheet extends StatefulWidget {
  final LatLng posicionInicial;
  const _MapaBottomSheet({required this.posicionInicial});

  @override
  State<_MapaBottomSheet> createState() => _MapaBottomSheetState();
}

class _MapaBottomSheetState extends State<_MapaBottomSheet> {
  late LatLng _posicion;
  final MapController _mapController = MapController();
  bool _mapaListo = false;

  @override
  void initState() {
    super.initState();
    _posicion = widget.posicionInicial;
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;

    return Container(
      height: screenH * 0.85,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        color: Colors.white,
      ),
      child: Column(
        children: [
          // Handle + cabecera
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Ajustar ubicación',
                        style: GoogleFonts.manrope(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, _posicion),
                      child: Text(
                        'Confirmar',
                        style: GoogleFonts.manrope(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.graphics,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  'Toca el mapa para mover el pin',
                  style: GoogleFonts.inter(
                      fontSize: 12, color: AppTheme.footer),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          const Divider(height: 1),

          // Mapa interactivo completo
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _posicion,
                    initialZoom: 16,
                    onMapReady: () => _mapaListo = true,
                    onTap: (_, punto) {
                      setState(() => _posicion = punto);
                      if (_mapaListo) {
                        _mapController.move(
                            punto, _mapController.camera.zoom);
                      }
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.frontend_flutter',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _posicion,
                          width: 48,
                          height: 48,
                          child: const _PinMarcador(),
                        ),
                      ],
                    ),
                  ],
                ),

                // Botón de recentrar al GPS actual
                Positioned(
                  bottom: 16,
                  right: 16,
                  child: FloatingActionButton.small(
                    onPressed: () async {
                      try {
                        final pos = await Geolocator.getCurrentPosition();
                        final nuevo = LatLng(pos.latitude, pos.longitude);
                        if (mounted) {
                          setState(() => _posicion = nuevo);
                          if (_mapaListo) {
                            _mapController.move(nuevo, 16);
                          }
                        }
                      } catch (_) {}
                    },
                    backgroundColor: Colors.white,
                    child: Icon(Icons.my_location,
                        color: AppTheme.graphics, size: 20),
                  ),
                ),
              ],
            ),
          ),

          // Coordenadas actuales
          Padding(
            padding: EdgeInsets.fromLTRB(
                16, 8, 16, 8 + MediaQuery.of(context).padding.bottom),
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 16, color: AppTheme.graphics),
                const SizedBox(width: 6),
                Text(
                  '${_posicion.latitude.toStringAsFixed(6)}, '
                  '${_posicion.longitude.toStringAsFixed(6)}',
                  style: GoogleFonts.inter(
                      fontSize: 12, color: AppTheme.footer),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Widgets de soporte ────────────────────────────────────────────

class _PinMarcador extends StatelessWidget {
  const _PinMarcador();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppTheme.graphics,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: AppTheme.graphics.withValues(alpha: 0.4),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Icon(Icons.location_on, color: Colors.white, size: 16),
        ),
        CustomPaint(
          size: const Size(10, 6),
          painter: _PinTailPainter(color: AppTheme.graphics),
        ),
      ],
    );
  }
}

class _PinTailPainter extends CustomPainter {
  final Color color;
  const _PinTailPainter({required this.color});

  @override
  void paint(ui.Canvas canvas, ui.Size size) {
    final paint = ui.Paint()..color = color;
    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _InfoUbicacion extends StatelessWidget {
  final double latitud;
  final double longitud;
  final String direccion;
  final VoidCallback onEditar;

  const _InfoUbicacion({
    required this.latitud,
    required this.longitud,
    required this.direccion,
    required this.onEditar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.foreground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppTheme.graphics.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.location_on_outlined,
                  color: AppTheme.graphics, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  direccion,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppTheme.objects,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onEditar,
                child: Icon(Icons.edit_outlined,
                    size: 16, color: AppTheme.graphics),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Divider(height: 1),
          const SizedBox(height: 6),
          Row(
            children: [
              _CoordChip(label: 'LAT', valor: latitud.toStringAsFixed(6)),
              const SizedBox(width: 8),
              _CoordChip(label: 'LNG', valor: longitud.toStringAsFixed(6)),
            ],
          ),
        ],
      ),
    );
  }
}

class _CoordChip extends StatelessWidget {
  final String label;
  final String valor;
  const _CoordChip({required this.label, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.graphics.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label  ',
            style: GoogleFonts.inter(
              fontSize: 10,
              color: AppTheme.graphics,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          Text(
            valor,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppTheme.objects,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _CargandoMapa extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.foreground,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppTheme.graphics),
            const SizedBox(height: 12),
            Text(
              'Obteniendo ubicación...',
              style: GoogleFonts.inter(fontSize: 13, color: AppTheme.footer),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorGps extends StatelessWidget {
  final VoidCallback onReintentar;
  const _ErrorGps({required this.onReintentar});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.foreground,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off_outlined, color: AppTheme.footer, size: 40),
            const SizedBox(height: 12),
            Text(
              'No se pudo obtener la ubicación',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppTheme.objects,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onReintentar,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.graphics,
              ),
            ),
          ],
        ),
      ),
    );
  }
}