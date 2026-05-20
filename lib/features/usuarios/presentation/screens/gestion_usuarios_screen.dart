import 'package:flutter/material.dart';
import 'package:frontend_flutter/features/encuestas/presentation/widgets/toast_helper.dart';
import 'package:frontend_flutter/features/usuarios/presentation/providers/usuarios_provider.dart';
import 'package:frontend_flutter/features/usuarios/presentation/widgets/build_lista_friltrada.dart';
import 'package:frontend_flutter/features/usuarios/presentation/widgets/header_region.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:frontend_flutter/presentation/widgets/app_drawer.dart';
import 'package:frontend_flutter/presentation/widgets/bottom_nav_bar.dart';
import 'package:frontend_flutter/features/auth/presentation/providers/auth_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class GestionUsuariosScreen extends StatefulWidget {
  const GestionUsuariosScreen({super.key});

  @override
  State<GestionUsuariosScreen> createState() => _GestionUsuariosScreenState();
}

class _GestionUsuariosScreenState extends State<GestionUsuariosScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  String _searchText = "";
  late final UsuariosProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = UsuariosProvider();
    _searchController.addListener(() {
      setState(() {
        _searchText = _searchController.text.toLowerCase();
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final authProvider = context.read<AuthProvider>();
        _provider.cargar(authProvider.rol);
      }
    });
  }

  @override
  void dispose() {
    _provider.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _escucharStatus() {
    if (_provider.status == UsuariosStatus.success ||
        _provider.status == UsuariosStatus.error) {
      ToastHelper.mostrar(
        context,
        mensaje: _provider.mensaje,
        icono: _provider.status == UsuariosStatus.success
            ? Icons.check_circle_outline_outlined
            : Icons.error_outline_outlined,
        color: _provider.status == UsuariosStatus.success
            ? Colors.green
            : AppTheme.danger,
      );
      _provider.resetStatus();
    }
  }

  @override
  @override
  Widget build(BuildContext context) {
    // Escuchamos el provider una sola vez para el rol
    final authProvider = context.read<AuthProvider>();
    final rolUsuario = authProvider.rol;
    final region =
        (authProvider.usuario?['region'] as Map?)?['nombre_region']
            as String? ??
        'SIN REGIÓN';

    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        key: _scaffoldKey, // Una sola llave, un solo Scaffold
        backgroundColor: AppTheme.background,
        drawer: const AppDrawer(),
        bottomNavigationBar: const AppBottomNavBar(currentIndex: 3),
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
            'Gestión de Usuarios',
            style: TextStyle(color: AppTheme.footerLight),
          ),
          actions: [
            IconButton(
              onPressed: () => _provider.cargar(rolUsuario),
              icon: const Icon(Icons.refresh, color: AppTheme.footerLight),
              tooltip: 'ACTUALIZAR',
            ),
          ],
        ),
        body: Consumer<UsuariosProvider>(
          builder: (context, provider, _) {
            // Usamos microtask para el toast y evitar el error de "rebuild during build"
            if (provider.status == UsuariosStatus.success ||
                provider.status == UsuariosStatus.error) {
              Future.microtask(() => _escucharStatus());
            }

            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return RefreshIndicator(
              onRefresh: () => provider.cargar(rolUsuario),
              color: AppTheme.graphics,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: HeaderRegion(
                      region: region,
                      rol: rolUsuario,
                      cantidad: provider.usuarios.length,
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppTheme.background,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.foooterDarkIcons,
                              blurRadius: 1,
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _searchController,
                          style: GoogleFonts.inter(fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'Buscar por nombre, apellido o correo...',
                            hintStyle: GoogleFonts.inter(
                              color: AppTheme.footer,
                              fontSize: 14,
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              color: AppTheme.footer,
                            ),
                            suffixIcon: _searchText.isNotEmpty
                                ? IconButton(
                                    onPressed: () => _searchController.clear(),
                                    icon: const Icon(Icons.clear, size: 18),
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  buildListaFiltrada(provider, rolUsuario, _searchText),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
