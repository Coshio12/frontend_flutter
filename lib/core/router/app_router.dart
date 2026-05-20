import 'package:frontend_flutter/features/auth/presentation/screens/login_screen.dart';
import 'package:frontend_flutter/features/encuestas/presentation/screens/detalle_encuesta_screen.dart';
import 'package:frontend_flutter/features/usuarios/presentation/screens/gestion_usuarios_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:frontend_flutter/features/dashboard/presentation/screens/dashboard.dart';
import 'package:frontend_flutter/features/auth/presentation/screens/auth_gate.dart';
import 'package:frontend_flutter/features/auth/presentation/providers/auth_provider.dart'
    as app_auth;

import 'package:frontend_flutter/features/encuestas/presentation/screens/encuestas_screen.dart';
import 'package:frontend_flutter/features/perfil/presentation/screens/perfil_screen.dart';
import 'package:frontend_flutter/features/encuestas/presentation/screens/nueva_encuesta_screen.dart';

GoRouter createRouter(app_auth.AuthProvider authProvider) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isAuthenticated = authProvider.isAuthenticated;
      final isChecking = authProvider.status == app_auth.AuthStatus.checking;
      final currentPath = state.matchedLocation;

      // Mientras verifica, quedarse en '/'
      if (isChecking) return currentPath == '/' ? null : '/';

      // No autenticado → solo puede estar en /login
      if (!isAuthenticated) {
        return currentPath == '/login' ? null : '/login';
      }

      // Autenticado → no puede estar en / ni en /login
      if (currentPath == '/' || currentPath == '/login') {
        return '/dashboard';
      }

      return null; // todo bien, no redirigir
    },

    refreshListenable: authProvider,
    routes: [
      GoRoute(path: '/', builder: (_, __) => const AuthGate()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/dashboard', builder: (_, __) => const Dashboard()),
      GoRoute(path: '/encuestas', builder: (_, __) => const EncuestasScreen()),
      GoRoute(
        path: '/encuestas/nueva',
        builder: (_, __) => const NuevaEncuestaScreen(),
      ),
      GoRoute(
        path: '/encuestas/detalle',
        builder: (context, state) {
          final encuesta = state.extra as Map<String, dynamic>;
          return DetalleEncuestaScreen(encuesta: encuesta);
        },
      ),
      GoRoute(path: '/perfil', builder: (_, __) => const PerfilScreen()),
      GoRoute(path: '/usuarios', builder: (_, __)=> const GestionUsuariosScreen()),
    ],
  );
}
