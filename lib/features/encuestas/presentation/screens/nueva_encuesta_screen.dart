import 'package:flutter/material.dart';
import 'package:frontend_flutter/features/alertas/presentation/provider/alerta_provider.dart';
import 'package:frontend_flutter/features/auth/presentation/providers/auth_provider.dart';
import 'package:frontend_flutter/features/encuestas/presentation/widgets/nueva_encuesta/paso_datos_personales.dart';
import 'package:frontend_flutter/features/encuestas/presentation/widgets/nueva_encuesta/paso_preguntas.dart';
import 'package:frontend_flutter/features/encuestas/presentation/widgets/toast_helper.dart';
import 'package:frontend_flutter/features/alertas/presentation/widgets/modal_ipif_resultado.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:frontend_flutter/features/encuestas/presentation/provider/encuesta_provider.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';

class NuevaEncuestaScreen extends StatefulWidget {
  const NuevaEncuestaScreen({super.key});

  @override
  State<NuevaEncuestaScreen> createState() => _NuevaEncuestaScreenState();
}

class _NuevaEncuestaScreenState extends State<NuevaEncuestaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _ciController = TextEditingController();
  double _latitud = 0;
  double _longitud = 0;

  int _paso = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<EncuestaProvider>().cargarPreguntas();
    });
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _ciController.dispose();
    super.dispose();
  }

  Future<void> _guardarEncuesta() async {
    final provider = context.read<EncuestaProvider>();

    final exito = await provider.procesoGuardado(
      nombre: _nombreController.text.trim().toUpperCase(),
      apellido: _apellidoController.text.trim().toUpperCase(),
      ci: _ciController.text.trim(),
      latitudManual: _latitud,
      longitudManual: _longitud,
    );

    if (!mounted) return;

    // ── Si el envío fue online y exitoso, mostramos el modal IPIF ──
    if (exito && !provider.ultimoEnvioFueOffline) {
      final ultima = provider.encuestas.isNotEmpty
          ? provider.encuestas.first
          : null;

      final valorIpif = ultima?['valor_ipif'] != null
          ? double.tryParse(ultima!['valor_ipif'].toString()) ?? 0.0
          : 0.0;
      final clasificacion =
          (ultima?['clasificacion'] as String?) ?? 'adecuadas';
      final idEncuesta = (ultima?['id_encuesta'] as String?) ?? '';
      final nombre =
          '${_nombreController.text.trim().toUpperCase()} ${_apellidoController.text.trim().toUpperCase()}';

      //  ¡NUEVO: Muestra el Toast aquí mismo antes de salir!
      ToastHelper.mostrar(
        context,
        mensaje:
            provider.mensaje, // Mostrará '✓ Encuesta guardada correctamente'
        icono: _getIconByStatus(provider),
        color: _getSnackBarColor(provider),
      );

      provider.resetStatus();
      context.pop(); // Cierra la pantalla

      final alertaProv = Provider.of<AlertaProvider>(context, listen: false);

      await Future.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;

      final rol = context.read<AuthProvider>().rol.toLowerCase();
      final esSupervisor = rol.contains('supervisor');
 
      await ModalIpifResultado.mostrar(
        context,
        idEncuesta: idEncuesta,
        alertaProvider: alertaProv,
        valorIpif: valorIpif,
        clasificacion: clasificacion,
        nombreEncuestado: nombre,
        esSupervisor: esSupervisor,   // ← NUEVO
      );
      return;
    }

    // ── Envío offline o error: comportamiento original ─────────────
    ToastHelper.mostrar(
      context,
      mensaje: provider.mensaje,
      icono: _getIconByStatus(provider),
      color: _getSnackBarColor(provider),
    );

    if (exito) {
      provider.resetStatus();
      context.pop();
    } else {
      provider.resetStatus();
    }
  }

  IconData _getIconByStatus(EncuestaProvider provider) {
    if (provider.status == EncuestaStatus.error) return Icons.error_outline;
    if (provider.ultimoEnvioFueOffline) return Icons.cloud_off;
    return Icons.check_circle_outline;
  }

  Color _getSnackBarColor(EncuestaProvider provider) {
    if (provider.status == EncuestaStatus.error) return AppTheme.danger;
    if (provider.status == EncuestaStatus.success) {
      return provider.ultimoEnvioFueOffline ? Colors.orange : Colors.green;
    }
    return AppTheme.graphics;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<EncuestaProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: AppTheme.background,
          appBar: AppBar(
            backgroundColor: AppTheme.foreground,
            automaticallyImplyLeading: false,
            leading: IconButton(
              onPressed: () {
                if (_paso == 1) {
                  setState(() => _paso = 0);
                } else {
                  context.pop();
                }
              },
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: AppTheme.footerLight,
              ),
            ),
            title: Text(
              _paso == 0 ? 'Datos del Encuestado' : 'Preguntas',
              style: const TextStyle(color: AppTheme.footerLight),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(4),
              child: LinearProgressIndicator(
                value: _paso == 0 ? 0.5 : 1.0,
                backgroundColor: AppTheme.foreground,
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.graphics),
              ),
            ),
          ),
          body: provider.isLoading
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Cargando...'),
                    ],
                  ),
                )
              : _paso == 0
              ? PasoDatosPersonales(
                  formKey: _formKey,
                  nombreController: _nombreController,
                  apellidoController: _apellidoController,
                  ciController: _ciController,
                  onUbicacionCambiada: (lat, lng, dir) {
                    _latitud = lat;
                    _longitud = lng;
                  },
                  onSiguiente: () {
                    if (_formKey.currentState!.validate()) {
                      setState(() => _paso = 1);
                    }
                  },
                )
              : PasoPreguntas(provider: provider, onGuardar: _guardarEncuesta),
        );
      },
    );
  }
}
