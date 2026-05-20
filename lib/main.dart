import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:frontend_flutter/core/router/app_router.dart';
import 'package:frontend_flutter/features/auth/data/services/auth_service.dart';
import 'package:frontend_flutter/features/auth/presentation/providers/auth_provider.dart'
    as app_auth;
import 'package:frontend_flutter/firebase_options.dart';
import 'package:frontend_flutter/presentation/theme/app_theme.dart';
import 'package:frontend_flutter/features/encuestas/presentation/provider/encuesta_provider.dart'
    as encuesta;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await AuthService().initialize();
  runApp(const MyApp());
}

final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();

class MyApp extends StatefulWidget {
  // ← cambiar a StatefulWidget
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}
class _MyAppState extends State<MyApp> {
  
  late final app_auth.AuthProvider _authProvider;
  late final router;

  @override
  void initState() {
    super.initState();
    _authProvider = app_auth.AuthProvider();
    router = createRouter(_authProvider); // ← se crea UNA sola vez
  }

  @override
  void dispose() {
    _authProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => app_auth.AuthProvider()),
        ChangeNotifierProvider(
          create: (_) => encuesta.EncuestaProvider(),
        ),
      ],
      child: Consumer<app_auth.AuthProvider>(
        builder: (context, authProvider, _) {
          final router = createRouter(authProvider);
          return MaterialApp.router(
            title: 'Aldeas Infantiles SOS',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            routerConfig: router,
            key: const Key('AppRouter'),
          );
        },
      ),
    );
  }
}
