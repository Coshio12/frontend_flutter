import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:frontend_flutter/features/alertas/presentation/provider/alerta_provider.dart';

class ModalIpifResultado extends StatefulWidget {
  final String idEncuesta;
  final double valorIpif;
  final String clasificacion;
  final String nombreEncuestado;
  final bool esSupervisor; // supervisor puede omitir notificar

  const ModalIpifResultado({
    super.key,
    required this.idEncuesta,
    required this.valorIpif,
    required this.clasificacion,
    required this.nombreEncuestado,
    this.esSupervisor = false,
  });

  static Future<void> mostrar(
    BuildContext context, {
    required AlertaProvider alertaProvider,
    required String idEncuesta,
    required double valorIpif,
    required String clasificacion,
    required String nombreEncuestado,
    bool esSupervisor = false,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: !esSupervisor ? false : true, // encuestador no puede cerrar antes de intentar
      builder: (_) => ChangeNotifierProvider.value(
        value: alertaProvider,
        child: ModalIpifResultado(
          idEncuesta: idEncuesta,
          valorIpif: valorIpif,
          clasificacion: clasificacion,
          nombreEncuestado: nombreEncuestado,
          esSupervisor: esSupervisor,
        ),
      ),
    );
  }

  @override
  State<ModalIpifResultado> createState() => _ModalIpifResultadoState();
}

class _ModalIpifResultadoState extends State<ModalIpifResultado> {
  bool _notificando = false;
  bool _notificado = false;
  bool _huboError = false;
  String? _mensajeRespuesta;

  @override
  void initState() {
    super.initState();
    // Encuestador: notifica automáticamente al abrir el modal
    if (!widget.esSupervisor) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _notificarAutomatico());
    }
  }

  Color get _colorClasificacion {
    switch (widget.clasificacion.toLowerCase()) {
      case 'adecuadas': return const Color(0xFF22C55E);
      case 'moderadas': return const Color(0xFFF59E0B);
      case 'bajas':     return const Color(0xFFF97316);
      case 'criticas':  return const Color(0xFFEF4444);
      default:          return AppTheme.graphics;
    }
  }

  IconData get _iconoClasificacion {
    switch (widget.clasificacion.toLowerCase()) {
      case 'adecuadas': return Icons.check_circle_rounded;
      case 'moderadas': return Icons.info_rounded;
      case 'bajas':     return Icons.warning_rounded;
      case 'criticas':  return Icons.crisis_alert_rounded;
      default:          return Icons.analytics_outlined;
    }
  }

  String get _etiquetaClasificacion {
    switch (widget.clasificacion.toLowerCase()) {
      case 'adecuadas': return 'Condiciones Adecuadas';
      case 'moderadas': return 'Condiciones Moderadas';
      case 'bajas':     return 'Condiciones Bajas';
      case 'criticas':  return 'Condiciones Críticas';
      default:          return widget.clasificacion;
    }
  }

  // Encuestador: notificación automática al abrir modal
  Future<void> _notificarAutomatico() async {
    setState(() { _notificando = true; _huboError = false; });
    final provider = context.read<AlertaProvider>();
    final resultado = await provider.notificarPorEncuesta(widget.idEncuesta);
    if (!mounted) return;
    setState(() {
      _notificando = false;
      _notificado = resultado.ok;
      _huboError = !resultado.ok;
      _mensajeRespuesta = resultado.mensaje;
    });
  }

  // Reintentar si hubo error
  Future<void> _reintentar() async {
    setState(() { _notificando = true; _huboError = false; _mensajeRespuesta = null; });
    final provider = context.read<AlertaProvider>();
    final resultado = await provider.notificarPorEncuesta(widget.idEncuesta);
    if (!mounted) return;
    setState(() {
      _notificando = false;
      _notificado = resultado.ok;
      _huboError = !resultado.ok;
      _mensajeRespuesta = resultado.mensaje;
    });
  }

  // Supervisor: notifica voluntariamente al admin
  Future<void> _notificarSupervisor() async {
    setState(() { _notificando = true; });
    final provider = context.read<AlertaProvider>();
    final resultado = await provider.notificarPorEncuesta(widget.idEncuesta);
    if (!mounted) return;
    setState(() {
      _notificando = false;
      _notificado = resultado.ok;
      _huboError = !resultado.ok;
      _mensajeRespuesta = resultado.mensaje;
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorClasificacion;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40, height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Ícono clasificación
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(_iconoClasificacion, color: color, size: 44),
          ),
          const SizedBox(height: 16),

          Text(
            'Encuesta Registrada',
            style: GoogleFonts.manrope(
              fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.letters,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.nombreEncuestado,
            style: GoogleFonts.inter(fontSize: 14, color: AppTheme.footer),
          ),
          const SizedBox(height: 24),

          // Tarjeta IPIF
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withValues(alpha: 0.25), width: 1.5),
            ),
            child: Column(
              children: [
                Text('Valor IPIF',
                  style: GoogleFonts.inter(
                    fontSize: 13, color: AppTheme.footer, fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${widget.valorIpif.toStringAsFixed(2)}%',
                  style: GoogleFonts.manrope(
                    fontSize: 42, fontWeight: FontWeight.w800, color: color,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
                  child: Text(
                    _etiquetaClasificacion,
                    style: GoogleFonts.manrope(
                      fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Estado de la notificación ─────────────────────────
          if (_notificando)
            _buildEstadoNotificando()
          else if (_notificado)
            _buildEstadoExito()
          else if (_huboError)
            _buildEstadoError()
          else if (!widget.esSupervisor)
            const SizedBox.shrink(), // encuestador: se mostrará al cargar

          const SizedBox(height: 16),

          // ── Botones según rol ─────────────────────────────────
          if (widget.esSupervisor) ...[
            // Supervisor: puede notificar al admin o cerrar sin hacerlo
            if (!_notificado)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _notificando ? null : _notificarSupervisor,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.graphics,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: _notificando
                      ? const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.notification_important_outlined, color: Colors.white),
                  label: Text(
                    _notificando ? 'Notificando...' : 'Notificar al administrador',
                    style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
          ] else if (_huboError) ...[
            // Encuestador con error: botón reintentar
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _reintentar,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                label: Text(
                  'Reintentar envío',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Botón cerrar (siempre visible para supervisor;
          // para encuestador solo si notificó o hubo error)
          if (widget.esSupervisor || _notificado || _huboError)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  'Cerrar',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w600, color: AppTheme.footer,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEstadoNotificando() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 18, height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Enviando alerta al supervisor...',
              style: GoogleFonts.inter(fontSize: 13, color: Colors.blue.shade800),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstadoExito() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline, color: Colors.green, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _mensajeRespuesta ?? 'Alerta enviada correctamente',
              style: GoogleFonts.inter(fontSize: 13, color: Colors.green.shade800),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstadoError() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _mensajeRespuesta ?? 'Error al enviar la alerta',
              style: GoogleFonts.inter(fontSize: 13, color: Colors.red.shade800),
            ),
          ),
        ],
      ),
    );
  }
}