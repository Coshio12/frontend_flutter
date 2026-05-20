// lib/features/encuestas/presentation/screens/encuestas_screen.dart
// MODIFICADO: agrega BotonAlertas en las actions del AppBar

import 'package:flutter/material.dart';
import 'package:frontend_flutter/features/auth/presentation/providers/auth_provider.dart';
import 'package:frontend_flutter/main.dart';
import 'package:frontend_flutter/presentation/widgets/bottom_nav_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:frontend_flutter/features/encuestas/presentation/provider/encuesta_provider.dart';
import 'package:frontend_flutter/features/encuestas/presentation/widgets/encuesta_empty_state.dart';
import 'package:frontend_flutter/features/encuestas/presentation/widgets/encuesta_historial_list.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:frontend_flutter/presentation/widgets/app_drawer.dart';
import 'package:frontend_flutter/features/encuestas/presentation/widgets/toast_helper.dart';
import 'package:frontend_flutter/features/alertas/presentation/widgets/panel_alertas.dart';

class EncuestasScreen extends StatefulWidget {
  const EncuestasScreen({super.key});

  @override
  State<EncuestasScreen> createState() => _EncuestasScreenState();
}

class _EncuestasScreenState extends State<EncuestasScreen> with RouteAware {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;

      final auth = context.read<AuthProvider>();
      final rol = auth.rol;
      final regionMap = auth.usuario?['region'] as Map?;
      final region = regionMap?['nombre_region']?.toString();

      final provider = context.read<EncuestaProvider>();
      provider.limpiarDatos();
      provider.cargarHistorialLocal();
      provider.cargarHistorialBackend(rol: rol, regionUsuario: region);
      provider.cargarPendientes();
    });

    _searchController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final modalRoute = ModalRoute.of(context);
    if (modalRoute != null) {
      routeObserver.subscribe(this, modalRoute);
    }
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this as RouteAware);
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didPopNext() {
    if (mounted) {
      final auth = context.read<AuthProvider>();
      context.read<EncuestaProvider>().cargarHistorialBackend(
        rol: auth.rol,
        regionUsuario:
            (auth.usuario?['region'] as Map?)?['nombre_region']?.toString(),
      );
      context.read<EncuestaProvider>().cargarPendientes();
    }
  }

  Future<void> _sincronizar(EncuestaProvider provider) async {
    await provider.sincronizarPendientes();
    if (!mounted) return;
    ToastHelper.mostrar(
      context,
      mensaje: provider.mensaje,
      icono: provider.status == EncuestaStatus.success
          ? Icons.check_circle_outline
          : Icons.error_outline,
      color: provider.status == EncuestaStatus.success
          ? Colors.green
          : Colors.red,
    );
    provider.resetStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<EncuestaProvider>(
      builder: (context, provider, _) => Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppTheme.background,

        appBar: AppBar(
          backgroundColor: AppTheme.foreground,
          automaticallyImplyLeading: false,
          leading: IconButton(
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            icon: const Icon(
              Icons.dehaze,
              color: AppTheme.footerLight,
              size: 28,
            ),
          ),
          title: const Text(
            'Encuestas Realizadas',
            style: TextStyle(color: AppTheme.footerLight),
          ),
          actions: [
            IconButton(
              onPressed: provider.refrescar,
              icon: const Icon(Icons.refresh, color: AppTheme.footerLight),
              tooltip: 'Actualizar',
            ),

            // ── NUEVO: botón de alertas con badge ──────────────────
            const BotonAlertas(),
            // ──────────────────────────────────────────────────────

            // Botón sincronizar con badge
            if (provider.pendientes > 0)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Badge(
                  label: Text('${provider.pendientes}'),
                  child: IconButton(
                    icon: const Icon(
                      Icons.cloud_upload_outlined,
                      color: AppTheme.footerLight,
                    ),
                    tooltip: 'Sincronizar con el servidor',
                    onPressed: provider.isLoading
                        ? null
                        : () => _sincronizar(provider),
                  ),
                ),
              ),
          ],
        ),

        drawer: const AppDrawer(),

        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push('/encuestas/nueva'),
          backgroundColor: AppTheme.graphics,
          icon: const Icon(Icons.add, color: Colors.white),
          label: Text(
            'Nueva Encuesta',
            style: GoogleFonts.manrope(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
        body: RefreshIndicator(
          onRefresh: () => context.read<EncuestaProvider>().refrescar(),
          color: AppTheme.graphics,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Buscador ─────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                  controller: _searchController,
                  onChanged: provider.buscar,
                  decoration: InputDecoration(
                    hintText: 'Buscar por nombre, CI o fecha...',
                    hintStyle: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppTheme.footer,
                    ),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: provider.textoBusqueda.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              provider.limpiarBusqueda();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppTheme.foreground,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              // ── Info de pendientes ────────────────────────────────
              if (provider.pendientes > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: _BannerPendientes(
                    cantidad: provider.pendientes,
                    onSincronizar: provider.isLoading
                        ? null
                        : () => _sincronizar(provider),
                  ),
                ),

              // ── Lista ─────────────────────────────────────────────
              Expanded(
                child: provider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : provider.historial.isEmpty
                        ? EncuestaEmptyState(
                            onNuevaEncuesta: () =>
                                context.push('/encuestas/nueva'),
                          )
                        : EncuestaHistorialList(
                            historial: provider.historial),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Banner de encuestas pendientes ────────────────────────────────
class _BannerPendientes extends StatelessWidget {
  final int cantidad;
  final VoidCallback? onSincronizar;

  const _BannerPendientes({
    required this.cantidad,
    required this.onSincronizar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off, color: Colors.orange, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$cantidad encuesta${cantidad > 1 ? 's' : ''} '
              'guardada${cantidad > 1 ? 's' : ''} localmente',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: Colors.orange.shade800,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: onSincronizar,
            style: TextButton.styleFrom(
              foregroundColor: Colors.orange.shade800,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: Text(
              'Sincronizar',
              style: GoogleFonts.manrope(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}