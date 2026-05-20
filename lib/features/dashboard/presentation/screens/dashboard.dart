import 'package:flutter/material.dart';
import 'package:frontend_flutter/presentation/widgets/bottom_nav_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:frontend_flutter/features/dashboard/presentation/provider/dashboard_provider.dart';
import 'package:frontend_flutter/features/dashboard/presentation/widgets/grafico_clasificaciones.dart';
import 'package:frontend_flutter/features/dashboard/presentation/widgets/lista_recientes.dart';
import 'package:frontend_flutter/features/dashboard/presentation/widgets/mapa_encuestas.dart';
import 'package:frontend_flutter/features/dashboard/presentation/widgets/tarjeta_metrica.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:frontend_flutter/presentation/widgets/app_drawer.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final DashboardProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = DashboardProvider();
    Future.microtask(() => _provider.cargar());
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Consumer<DashboardProvider>(
        builder: (context, provider, _) {
          return Scaffold(
            key: _scaffoldKey,
            backgroundColor: AppTheme.background,
            drawer: const AppDrawer(),

            // ── AppBar flotante sobre el header ────────────────
            extendBodyBehindAppBar: true,
            appBar: AppBar(
              backgroundColor: AppTheme.foreground,
              elevation: 0,
              automaticallyImplyLeading: false,
              leading: IconButton(
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                icon: const Icon(
                  Icons.dehaze,
                  color: AppTheme.footerLight,
                  size: 26,
                ),
              ),
              title: const Text(
                'Estadisticas',
                style: TextStyle(color: AppTheme.footerLight),
              ),
              actions: [
                IconButton(
                  onPressed: provider.cargar,
                  icon: const Icon(Icons.refresh, color: AppTheme.footerLight),
                  tooltip: 'Actualizar',
                ),
                const SizedBox(width: 4),
              ],
            ),
            bottomNavigationBar: const AppBottomNavBar(currentIndex: 0),
            body: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: provider.cargar,
                    color: AppTheme.graphics,
                    child: CustomScrollView(
                      slivers: [
                        // ── Contenido ──────────────────────────
                        SliverPadding(
                          padding: const EdgeInsets.all(16),
                          sliver: SliverList(
                            delegate: SliverChildListDelegate([
                              // ── Métricas principales ──────────
                              if (provider.metricas != null) ...[
                                // Grid 2×2 de métricas
                                GridView.count(
                                  crossAxisCount: 2,
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 1,
                                  children: [
                                    TarjetaMetrica(
                                      label: 'Total Encuestas',
                                      valor:
                                          '${provider.metricas!.totalEncuestas}',
                                      icono: Icons.fact_check_outlined,
                                      color: AppTheme.graphics,
                                    ),
                                    TarjetaMetrica(
                                      label: 'Promedio IPIF',
                                      valor: provider.metricas!.promedioIpif
                                          .toStringAsFixed(1),
                                      icono: Icons.insert_chart_outlined,
                                      color: _colorIpif(
                                        provider.metricas!.promedioIpif,
                                      ),
                                      subtitulo: _clasificacionTexto(
                                        provider.metricas!.promedioIpif,
                                      ),
                                    ),
                                    TarjetaMetrica(
                                      label: 'Adecuadas',
                                      valor: '${provider.metricas!.adecuadas}',
                                      icono: Icons.check_circle_outline,
                                      color: Colors.green,
                                    ),
                                    TarjetaMetrica(
                                      label: 'Por Sincronizar',
                                      valor:
                                          '${provider.metricas!.encuestasPendientes}',
                                      icono: Icons.cloud_off_outlined,
                                      color: Colors.orange,
                                    ),
                                  ],
                                ),
                                // ── Gráfico de clasificaciones ──
                                GraficoClasificaciones(
                                  adecuadas: provider.metricas!.adecuadas,
                                  moderadas: provider.metricas!.moderadas,
                                  criticas: provider.metricas!.criticas,
                                  bajas: provider.metricas!.bajas,
                                ),
                                const SizedBox(height: 16),

                                // ── Mapa ───────────────────────
                                MapaEncuestas(
                                  ubicaciones: provider.metricas!.ubicaciones,
                                ),
                                const SizedBox(height: 16),

                                // ── Lista recientes ─────────────
                                ListaRecientes(
                                  encuestas: provider.metricas!.recientes,
                                ),
                                const SizedBox(height: 16),
                              ],

                              // ── Botón nueva encuesta ──────────
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: FilledButton.icon(
                                  onPressed: () =>
                                      context.push('/encuestas/nueva'),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppTheme.graphics,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  icon: const Icon(Icons.add),
                                  label: Text(
                                    'Nueva Encuesta',
                                    style: GoogleFonts.manrope(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),
                            ]),
                          ),
                        ),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }

  Color _colorIpif(double v) {
    if (v >= 75) return Colors.green;
    if (v >= 50) return Colors.orange;
    if (v >= 25) return Colors.deepOrange;
    return AppTheme.danger;
  }

  String _clasificacionTexto(double v) {
    if (v >= 75) return 'ADECUADO';
    if (v >= 50) return 'MODERADO';
    if (v >= 25) return 'CRITICO';
    return 'BAJO';
  }
}
