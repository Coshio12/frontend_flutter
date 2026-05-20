import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:frontend_flutter/core/services/secure_storage_service.dart';
import 'package:frontend_flutter/core/services/permission_service.dart'; // ← NUEVO

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final _firebaseAuth = FirebaseAuth.instance;
  final _storage      = SecureStorageService();
  final _permissions  = PermissionService(); // ← NUEVO
  bool _initialized   = false;

  String get _baseUrl => dotenv.env['API_BASE_URL'] ?? 'http://10.0.2.2:8080';

  Future<void> initialize() async {
    if (_initialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: dotenv.env['GOOGLE_SERVER_CLIENT_ID'],
    );
    _initialized = true;
  }

  /// Intenta restaurar sesión al arrancar la app.
  /// Llama esto en main.dart antes de runApp o en el primer widget.
  Future<void> tryRestoreSession() async {
    final authenticated = await _storage.isAuthenticated();
    if (authenticated) {
      // Recarga permisos desde el usuario guardado en storage
      await _permissions.cargar();
    }
  }

  Future<Map<String, dynamic>?> signInWithGoogle() async {
    await initialize();

    try {
      final GoogleSignInAccount googleUser =
          await GoogleSignIn.instance.authenticate();

      final String? idToken = googleUser.authentication.idToken;

      final GoogleSignInClientAuthorization clientAuth =
          await googleUser.authorizationClient
              .authorizeScopes(['email', 'profile']);

      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: clientAuth.accessToken,
      );

      final UserCredential userCredential =
          await _firebaseAuth.signInWithCredential(credential);

      final String? firebaseIdToken =
          await userCredential.user?.getIdToken();

      final response = await http.post(
        Uri.parse('$_baseUrl/auth/firebase'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'idToken': firebaseIdToken}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;

        await _storage.saveToken(data['access_token']);
        await _storage.saveUser(Map<String, dynamic>.from(data['usuario']));

        // ✅ NUEVO: carga los permisos en memoria para que toda la UI
        //          pueda consultarlos de forma síncrona con puede()
        await _permissions.cargar();

        return data;
      }

      throw Exception('Error backend: ${response.statusCode} ${response.body}');
    } catch (e, st) {
      print('ERROR LOGIN GOOGLE => $e\n$st');
      rethrow;
    }
  }

  Future<bool> isAuthenticated() async {
    final token = await _storage.getToken();
    if (token == null) return false;
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/auth/me'),
            headers: {
              'Content-type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (_) {
      return token.isNotEmpty;
    }
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    await _storage.clearAll();
    _permissions.limpiar(); // ✅ NUEVO: limpia cache de permisos
  }
}