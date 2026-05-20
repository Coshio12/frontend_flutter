import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:frontend_flutter/features/auth/presentation/providers/auth_provider.dart';
import 'package:frontend_flutter/features/auth/presentation/screens/login_screen.dart';
import 'package:frontend_flutter/features/dashboard/presentation/screens/dashboard.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _verificado = false;   // ← evita llamar verificarSesion más de una vez

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_verificado) {
      _verificado = true;
      // Usamos microtask para sacar la ejecución del ciclo de build actual
      Future.microtask(() {
        if (mounted) {
          context.read<AuthProvider>().verificarSesion();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = context.watch<AuthProvider>().status;

    if (status == AuthStatus.checking) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (status == AuthStatus.authenticated) {
      return const Dashboard();
    }

    return const LoginScreen();
  }
}