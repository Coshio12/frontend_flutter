import 'package:delightful_toast/delight_toast.dart';
import 'package:delightful_toast/toast/components/toast_card.dart';
import 'package:flutter/widgets.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';

class ToastHelper {
  static void mostrar(BuildContext context, {
    required String mensaje,
    required IconData icono,
    required Color color,
  }) {
    DelightToastBar(
      autoDismiss: true,
      builder: (context) => ToastCard(
        leading: Icon(icono, size: 28, color: color),
        title: Text(
          mensaje,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
        shadowColor: AppTheme.backgroudDark.withValues(alpha: 0.1),
      ),
    ).show(context);
  }
}