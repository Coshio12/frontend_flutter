import 'package:flutter/material.dart';
import 'package:frontend_flutter/features/alertas/data/models/alerta_model.dart';
import 'package:frontend_flutter/features/alertas/presentation/provider/alerta_provider.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

enum ModoTarjeta {
  soloLectura,          // admin / encuestador (enviadas)
  supervisorRecibida,   // supervisor: marcar visto + reenviar al admin
  encuestadorReintentar // encuestador: botón reintentar
}

class TarjetaAlerta extends StatefulWidget {
  final AlertaModel alerta;
  final ModoTarjeta modo;

  const TarjetaAlerta({
    super.key,
    required this.alerta,
    required this.modo,
  });

  @override
  State<TarjetaAlerta> createState() => _TarjetaAlertaState();
}

class _TarjetaAlertaState extends State<TarjetaAlerta> {
  bool _accionando = false;

  Color get _colorNivel {
    switch (widget.alerta.nivel) {
      case 'criticas':  return const Color(0xFFEF4444);
      case 'bajas':     return const Color(0xFFF97316);
      case 'moderadas': return const Color(0xFFF59E0B);
      case 'adecuadas': return const Color(0xFF22C55E);
      default:          return AppTheme.graphics;
    }
  }

  IconData get _iconoNivel {
    switch (widget.alerta.nivel) {
      case 'criticas':  return Icons.crisis_alert_rounded;
      case 'bajas':     return Icons.warning_amber_rounded;
      case 'moderadas': return Icons.info_rounded;
      case 'adecuadas': return Icons.check_circle_rounded;
      default:          return Icons.notifications_rounded;
    }
  }

  String get _etiquetaNivel {
    switch (widget.alerta.nivel) {
      case 'criticas':  return 'CRÍTICA';
      case 'bajas':     return 'BAJA';
      case 'moderadas': return 'MODERADA';
      case 'adecuadas': return 'ADECUADA';
      default:          return widget.alerta.nivel.toUpperCase();
    }
  }

  String _formatFecha(DateTime fecha) {
    final diff = DateTime.now().difference(fecha);
    if (diff.inMinutes < 1)  return 'Ahora';
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours < 24)   return 'Hace ${diff.inHours} h';
    return '${fecha.day}/${fecha.month}/${fecha.year}';
  }

  // Supervisor: marcar como vista
  Future<void> _marcarVisto() async {
    setState(() => _accionando = true);
    await context.read<AlertaProvider>().marcarVisto(widget.alerta.idAlerta);
    if (!mounted) return;
    setState(() => _accionando = false);
  }

  // Supervisor: reenviar al admin
  Future<void> _reenviarAlAdmin() async {
    setState(() => _accionando = true);
    final resultado = await context
        .read<AlertaProvider>()
        .notificarAlerta(widget.alerta.idAlerta);
    if (!mounted) return;
    setState(() => _accionando = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(resultado.mensaje),
        backgroundColor: resultado.ok ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // Encuestador: reintentar envío fallido
  Future<void> _reintentar() async {
    setState(() => _accionando = true);
    final resultado = await context
        .read<AlertaProvider>()
        .notificarAlerta(widget.alerta.idAlerta);
    if (!mounted) return;
    setState(() => _accionando = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(resultado.mensaje),
        backgroundColor: resultado.ok ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final alerta = widget.alerta;
    final color  = _colorNivel;
    final noVista = !alerta.visto;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        // Resaltar levemente las no vistas para supervisor/admin
        color: noVista && widget.modo == ModoTarjeta.supervisorRecibida
            ? const Color(0xFFFFF8F0)
            : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: color, width: 4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6, offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Nivel + fecha + badge "nueva"
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_iconoNivel, color: color, size: 12),
                      const SizedBox(width: 4),
                      Text(_etiquetaNivel,
                        style: GoogleFonts.manrope(
                          fontSize: 10, fontWeight: FontWeight.w800, color: color,
                        ),
                      ),
                    ],
                  ),
                ),
                if (noVista && widget.modo == ModoTarjeta.supervisorRecibida) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('NUEVA',
                      style: TextStyle(
                        color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                Text(_formatFecha(alerta.createdAt),
                  style: GoogleFonts.inter(fontSize: 11, color: AppTheme.footer),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Mensaje
            Text(alerta.mensaje,
              style: GoogleFonts.inter(
                fontSize: 13, color: AppTheme.letters, fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),

            // Encuestado
            Text(
              '${alerta.nombreEncuestado} ${alerta.apellidoEncuestado}',
              style: GoogleFonts.manrope(
                fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.letters,
              ),
            ),
            if (alerta.nombreUsuario != null || alerta.nombreRegion != null)
              Text(
                [
                  if (alerta.nombreUsuario != null) 'Por: ${alerta.nombreUsuario}',
                  if (alerta.nombreRegion != null) 'Región: ${alerta.nombreRegion}',
                ].join(' • '),
                style: GoogleFonts.inter(fontSize: 11, color: AppTheme.footer),
              ),

            const SizedBox(height: 10),

            // IPIF + acciones
            Row(
              children: [
                if (alerta.valorIpif != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: color.withOpacity(0.3), width: 1),
                    ),
                    child: Text(
                      'IPIF: ${alerta.valorIpif!.toStringAsFixed(2)}%',
                      style: GoogleFonts.manrope(
                        fontSize: 11, fontWeight: FontWeight.w700, color: color,
                      ),
                    ),
                  ),
                const Spacer(),

                // ── Acciones según modo ──────────────────────────
                if (widget.modo == ModoTarjeta.soloLectura)
                  _chipNotificada(alerta)

                else if (widget.modo == ModoTarjeta.supervisorRecibida)
                  _botonesSupervidor(alerta)

                else if (widget.modo == ModoTarjeta.encuestadorReintentar)
                  _botonReintentar(),
              ],
            ),

            if (alerta.notificado && alerta.notificadoAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Enviada el ${_formatFecha(alerta.notificadoAt!)}',
                  style: GoogleFonts.inter(
                    fontSize: 11, color: AppTheme.footer, fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _chipNotificada(AlertaModel alerta) {
    return Row(
      children: [
        Icon(
          alerta.visto ? Icons.visibility_rounded : Icons.check_circle_rounded,
          color: const Color(0xFF22C55E), size: 14,
        ),
        const SizedBox(width: 4),
        Text(
          alerta.visto ? 'Vista' : 'Enviada',
          style: GoogleFonts.inter(
            fontSize: 12, color: const Color(0xFF22C55E), fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _botonesSupervidor(AlertaModel alerta) {
    return Row(
      children: [
        // Marcar como vista
        if (!alerta.visto)
          SizedBox(
            height: 30,
            child: OutlinedButton.icon(
              onPressed: _accionando ? null : _marcarVisto,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                side: BorderSide(color: Colors.grey.shade300),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              icon: const Icon(Icons.visibility_rounded, size: 13, color: Colors.grey),
              label: Text('Visto',
                style: GoogleFonts.manrope(fontSize: 11, color: Colors.grey.shade700),
              ),
            ),
          ),
        const SizedBox(width: 6),
        // Reenviar al admin
        if (!alerta.notificado)
          SizedBox(
            height: 30,
            child: FilledButton.icon(
              onPressed: _accionando ? null : _reenviarAlAdmin,
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.graphics,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              icon: _accionando
                  ? const SizedBox(width: 12, height: 12,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.send_rounded, size: 13, color: Colors.white),
              label: Text(
                _accionando ? '...' : 'Notificar admin',
                style: GoogleFonts.manrope(
                  fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white,
                ),
              ),
            ),
          )
        else
          _chipNotificada(alerta),
      ],
    );
  }

  Widget _botonReintentar() {
    return SizedBox(
      height: 30,
      child: FilledButton.icon(
        onPressed: _accionando ? null : _reintentar,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFFEF4444),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        icon: _accionando
            ? const SizedBox(width: 12, height: 12,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : const Icon(Icons.refresh_rounded, size: 14, color: Colors.white),
        label: Text(
          _accionando ? 'Enviando...' : 'Reintentar',
          style: GoogleFonts.manrope(
            fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white,
          ),
        ),
      ),
    );
  }
}