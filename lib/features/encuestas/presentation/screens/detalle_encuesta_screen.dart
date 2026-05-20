import 'package:flutter/material.dart';
import 'package:frontend_flutter/features/encuestas/presentation/widgets/detalle/banner_edicion.dart';
import 'package:frontend_flutter/features/encuestas/presentation/widgets/detalle/botones.dart';
import 'package:frontend_flutter/features/encuestas/presentation/widgets/detalle/ipif_badge.dart';
import 'package:frontend_flutter/features/encuestas/presentation/widgets/detalle/seccion_dimension.dart';
import 'package:frontend_flutter/features/encuestas/presentation/widgets/detalle/tarjeta_resumen.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:frontend_flutter/features/encuestas/presentation/widgets/toast_helper.dart';
import 'package:frontend_flutter/features/encuestas/presentation/provider/detalle_encuesta_provider.dart';
import 'package:frontend_flutter/features/auth/presentation/providers/auth_provider.dart';

class DetalleEncuestaScreen extends StatefulWidget {
  final Map<String, dynamic> encuesta;
  const DetalleEncuestaScreen({super.key, required this.encuesta});

  @override
  State<DetalleEncuestaScreen> createState() => _DetalleEncuestaScreenState();
}

class _DetalleEncuestaScreenState extends State<DetalleEncuestaScreen> {
  late final DetalleEncuestaProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = DetalleEncuestaProvider();
    Future.microtask(() => _provider.cargar(widget.encuesta));
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  /// Evalúa si el usuario logueado puede editar las respuestas de esta encuesta.
  /// Se apoya en [widget.encuesta] como fuente de verdad de los IDs del creador,
  /// ya que [provider.encuesta] puede estar vacío durante la carga inicial.
  bool _calcularEsEditable(AuthProvider authProvider) {
    final rol = authProvider.rol.toLowerCase();

    // Admins siempre pueden editar
    if (rol.contains('admin')) return true;

    final idLogueado =
        (authProvider.usuario?['id'] ?? authProvider.usuario?['id_usuario'])
            ?.toString()
            .trim();

    // Encuestas guardadas offline (locales) siempre son editables
    final esLocal = widget.encuesta['_es_local'] == true;
    if (esLocal) return true;

    // Compara con el creador de la encuesta
    final usuarioCreador = widget.encuesta['usuario'] as Map?;
    final idCreador =
        (usuarioCreador?['id'] ?? usuarioCreador?['id_usuario'])
            ?.toString()
            .trim();

    // Si no hay datos de creador, permitimos edición (mejor UX que bloquear)
    if (idCreador == null || idCreador.isEmpty) return true;

    return idLogueado != null && idLogueado == idCreador;
  }

  Future<bool> _onWillPop() async {
    if (!_provider.hayCambios) return true;
    final salir = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Cambios sin guardar',
          style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Tienes respuestas modificadas que no han sido guardadas. '
          '¿Deseas salir de todos modos?',
          style: GoogleFonts.inter(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancelar', style: TextStyle(color: AppTheme.footer)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.danger,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Salir sin guardar'),
          ),
        ],
      ),
    );
    return salir ?? false;
  }

  Future<void> _guardar() async {
    final exito = await _provider.guardarCambios();
    if (!mounted) return;
    ToastHelper.mostrar(
      context,
      mensaje: _provider.mensaje,
      icono: exito ? Icons.check_circle_outline : Icons.error_outline,
      color: exito ? Colors.green : AppTheme.danger,
    );
    _provider.resetStatus();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Consumer<DetalleEncuestaProvider>(
        builder: (context, provider, _) {
          final authProvider = context.read<AuthProvider>();
          final esEditable = _calcularEsEditable(authProvider);

          return PopScope(
            canPop: !provider.hayCambios,
            onPopInvokedWithResult: (didPop, _) async {
              if (!didPop && provider.hayCambios) {
                final salir = await _onWillPop();
                if (salir && mounted) context.pop();
              }
            },
            child: Scaffold(
              backgroundColor: AppTheme.background,
              appBar: _buildAppBar(provider),
              body: provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _buildBody(provider, esEditable),
              bottomNavigationBar: provider.hayCambios
                  ? BarraGuardar(
                      isSaving: provider.isSaving,
                      onGuardar: _guardar,
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(DetalleEncuestaProvider provider) {
    final enc = provider.encuesta.isNotEmpty
        ? provider.encuesta
        : widget.encuesta;
    return AppBar(
      backgroundColor: AppTheme.foreground,
      automaticallyImplyLeading: false,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: AppTheme.footerLight),
        onPressed: () async {
          if (provider.hayCambios) {
            final salir = await _onWillPop();
            if (salir && mounted) context.pop();
          } else {
            context.pop();
          }
        },
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${enc['nombre_encuestado'] ?? ''} ${enc['apellido_encuestado'] ?? ''}',
            style: GoogleFonts.manrope(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppTheme.footerLight,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            'CI: ${enc['ci_encuestado'] ?? ''}',
            style: GoogleFonts.inter(fontSize: 11, color: AppTheme.graphics),
          ),
        ],
      ),
      actions: [
        if (enc['valor_ipif'] != null)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IpifBadge(valor: enc['valor_ipif']),
          ),
      ],
    );
  }

  Widget _buildBody(DetalleEncuestaProvider provider, bool esEditable) {
    return Consumer<DetalleEncuestaProvider>(
      builder: (context, deProvider, child) {
        final enc = deProvider.encuesta.isNotEmpty
            ? deProvider.encuesta
            : widget.encuesta;
        final dimensiones = deProvider.preguntasPorDimension;

        if (dimensiones.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: TarjetaResumen(encuesta: enc)),
            SliverToBoxAdapter(child: const BannerEdicion()),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final nombre = dimensiones.keys.elementAt(i);
                  final preguntas = dimensiones[nombre]!;

                  // FIX: IgnorePointer envuelve solo cada SeccionDimension,
                  // no el CustomScrollView completo, para que el scroll
                  // siempre funcione independientemente de los permisos.
                  return IgnorePointer(
                    ignoring: !esEditable,
                    child: SeccionDimension(
                      nombre: nombre,
                      preguntas: preguntas,
                      respuestas: deProvider.respuestasEditadas,
                      onCambio: deProvider.cambiarRespuesta,
                    ),
                  );
                },
                childCount: dimensiones.length,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        );
      },
    );
  }
}