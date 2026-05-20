import 'package:flutter/material.dart';
import 'package:frontend_flutter/features/alertas/presentation/widgets/panel_alertas_sheet.dart';
import 'package:frontend_flutter/features/auth/presentation/providers/auth_provider.dart';
import 'package:provider/provider.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:frontend_flutter/features/alertas/presentation/provider/alerta_provider.dart';

class BotonAlertas extends StatefulWidget {
  const BotonAlertas({super.key});

  @override
  State<BotonAlertas> createState() => _BotonAlertasState();
}

class _BotonAlertasState extends State<BotonAlertas> {
  late final AlertaProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = AlertaProvider();
    Future.microtask(_provider.cargarAlertas);
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  void _abrirPanel() {
    _provider.cargarAlertas();
    final rol = context.read<AuthProvider>().rol;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ChangeNotifierProvider.value(
        value: _provider,
        child: PanelAlertasSheet(rol: rol),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _provider,
      builder: (_, __) {
        final count = _provider.noVistas;
        return Padding(
          padding: const EdgeInsets.only(right: 4),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: AppTheme.footerLight,
                ),
                tooltip: 'Alertas',
                onPressed: _abrirPanel,
              ),
              if (count > 0)
                Positioned(
                  top: 6, right: 6,
                  child: IgnorePointer(
                    child: Container(
                      width: 18, height: 18,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        count > 99 ? '99+' : '$count',
                        style: const TextStyle(
                          color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}