import 'package:flutter/material.dart';
import 'package:frontend_flutter/features/alertas/presentation/provider/alerta_provider.dart';
import 'package:frontend_flutter/features/alertas/presentation/widgets/lista_alertas.dart';
import 'package:frontend_flutter/features/alertas/presentation/widgets/tarjeta_alerta.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class PanelAlertasSheet extends StatefulWidget {
  final String rol; // 'encuestador' | 'supervisor' | 'admin'

  const PanelAlertasSheet({super.key, required this.rol});

  @override
  State<PanelAlertasSheet> createState() => _PanelAlertasSheetState();
}

class _PanelAlertasSheetState extends State<PanelAlertasSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  bool get _esSupervisor => widget.rol.toLowerCase().contains('supervisor');
  bool get _esAdmin => widget.rol.toLowerCase().contains('admin');

  @override
  void initState() {
    super.initState();
    // Encuestador: 2 tabs (enviadas / con error)
    // Supervisor:  2 tabs (recibidas / enviadas al admin)
    // Admin:       1 tab  (todas)
    _tabController = TabController(length: _esAdmin ? 1 : 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;

    return Container(
      height: screenH * 0.85,
      decoration: const BoxDecoration(
        color: Color(0xFFF8F9FA),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12, bottom: 4),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                const Icon(
                  Icons.notifications_rounded,
                  color: AppTheme.graphics,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Text(
                  'Centro de Alertas',
                  style: GoogleFonts.manrope(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.letters,
                  ),
                ),
                const Spacer(),
                Selector<AlertaProvider, int>(
                  selector: (_, p) => p.noVistas,
                  builder: (_, count, __) {
                    if (count == 0) return const SizedBox.shrink();
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$count nueva${count > 1 ? 's' : ''}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // Tabs (no las muestra si es admin con 1 sola pestaña)
          if (!_esAdmin)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TabBar(
                controller: _tabController,
                labelColor: AppTheme.graphics,
                unselectedLabelColor: AppTheme.footer,
                indicatorColor: AppTheme.graphics,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelStyle: GoogleFonts.manrope(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
                unselectedLabelStyle: GoogleFonts.inter(
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
                tabs: _esSupervisor
                    ? const [
                        Tab(text: 'Recibidas'),
                        Tab(text: 'Enviadas al admin'),
                      ]
                    : const [Tab(text: 'Enviadas'), Tab(text: 'Con error')],
              ),
            ),

          const SizedBox(height: 8),

          // Contenido
          Expanded(
            child: Selector<AlertaProvider, (bool, AlertaStatus, int)>(
              selector: (_, p) => (p.isLoading, p.status, p.alertas.length),
              builder: (context, data, __) {
                final provider = context.read<AlertaProvider>();
                final isLoading = data.$1;
                final status = data.$2;
                final alertas = provider.alertas;

                if (isLoading && alertas.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (status == AlertaStatus.error) {
                  return _buildError(context, provider);
                }

                // ── ADMIN: ve todo, solo lectura ──────────────────
                if (_esAdmin) {
                  return ListaAlertas(
                    alertas: alertas,
                    emptyMessage: 'No hay alertas registradas',
                    emptyIcon: Icons.notifications_off_outlined,
                    modo: ModoTarjeta.soloLectura,
                  );
                }

                // ── SUPERVISOR ────────────────────────────────────
                if (_esSupervisor) {
                  final recibidas =
                      alertas.where((a) => a.notificado && !a.visto).toList()
                        ..addAll(alertas.where((a) => a.notificado && a.visto));
                  final enviadas = alertas.where((a) => a.notificado).toList();

                  return TabBarView(
                    controller: _tabController,
                    children: [
                      // Recibidas: puede marcar como visto + reenviar al admin
                      ListaAlertas(
                        alertas: recibidas,
                        emptyMessage: 'No hay alertas recibidas',
                        emptyIcon: Icons.mark_email_read_outlined,
                        modo: ModoTarjeta.supervisorRecibida,
                      ),
                      // Enviadas al admin: solo lectura
                      ListaAlertas(
                        alertas: enviadas,
                        emptyMessage: 'No has enviado alertas al admin aún',
                        emptyIcon: Icons.send_outlined,
                        modo: ModoTarjeta.soloLectura,
                      ),
                    ],
                  );
                }

                // ── ENCUESTADOR ───────────────────────────────────
                final enviadas = alertas.where((a) => a.notificado).toList();
                final conError = alertas.where((a) => !a.notificado).toList();

                return TabBarView(
                  controller: _tabController,
                  children: [
                    // Enviadas correctamente
                    ListaAlertas(
                      alertas: enviadas,
                      emptyMessage: 'Aún no has enviado alertas',
                      emptyIcon: Icons.check_circle_outline,
                      modo: ModoTarjeta.soloLectura,
                    ),
                    // Con error: puede reintentar
                    ListaAlertas(
                      alertas: conError,
                      emptyMessage: 'No hay alertas con error',
                      emptyIcon: Icons.thumb_up_outlined,
                      modo: ModoTarjeta.encuestadorReintentar,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, AlertaProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 40),
          const SizedBox(height: 12),
          Text(
            provider.mensaje.isNotEmpty
                ? provider.mensaje
                : 'Error al cargar alertas',
            style: GoogleFonts.inter(fontSize: 14, color: AppTheme.footer),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: provider.cargarAlertas,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.graphics),
          ),
        ],
      ),
    );
  }
}
