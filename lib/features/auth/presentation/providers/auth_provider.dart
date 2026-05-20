import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:frontend_flutter/core/services/secure_storage_service.dart';
import 'package:frontend_flutter/features/auth/data/services/auth_service.dart';
import 'package:http/http.dart' as http;

enum AuthStatus { checking, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final _authService = AuthService();
  final _storage = SecureStorageService();

  AuthStatus _status = AuthStatus.checking;
  Map<String, dynamic>? _usuario;
  bool _verificando = false; // ← guard

  AuthStatus get status => _status;
  Map<String, dynamic>? get usuario => _usuario;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  String get nombreUsuario => _usuario?['nombre_usuario'] ?? 'Usuario';
  String get email => _usuario?['email'] ?? '';
  String get foto => _usuario?['foto'] ?? '';
  String get rol {
    final rolData = _usuario?['rol'];

    debugPrint("Contenido de rolData: $rolData - tipo: ${rolData.runtimeType}");

    if (rolData is Map) {
      return rolData['nombre_rol'] ?? 'Sin rol';
    }
    return 'prueba';
  }

  Future<void> verificarSesion() async {
    if (_verificando) return;
    _verificando = true;
    _status = AuthStatus.checking;
    notifyListeners();

    try {
      final token = await _storage.getToken();
      if (token != null) {
        // En lugar de solo verificar, trae los datos actualizados
        final response = await http.get(
          Uri.parse('${dotenv.env['API_BASE_URL']}/auth/me'),
          headers: {'Authorization': 'Bearer $token'},
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          _usuario = data; // Aquí ya viene con el rol cargado del back
          if (_esUsuarioPermitido(data)) {
            _usuario = data;
            await _storage.saveUser(data); // Actualizamos el storage local
            _status = AuthStatus.authenticated;
          }
        } else {
          await _authService.signOut();
          _usuario = null;
          _status = AuthStatus.unauthenticated;
        }
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (e) {
      _status = AuthStatus.unauthenticated;
    } finally {
      _verificando = false;
      notifyListeners();
    }
  }

  Future<bool> loginConGoogle() async {
    try {
      final result = await _authService.signInWithGoogle();
      if (result != null) {
        final datosLogin = Map<String,dynamic>.from(result['usuario']);

        if (_esUsuarioPermitido(datosLogin)) {
          _usuario = datosLogin;
          _status = AuthStatus.authenticated;
          notifyListeners();
          return true;
        }else {
          await _authService.signOut();
          _usuario = null;
          _status = AuthStatus.unauthenticated;
          notifyListeners();
          throw 'Acceso denegado: Tu cuenta esta suspendida o no tienes un ol autorizado';
        }
      }
      return false;
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> cerrarSesion() async {
    await _authService.signOut();
    _usuario = null;
    _status = AuthStatus.unauthenticated;
    _verificando = false;
    notifyListeners();
  }

  // auth_provider.dart
  bool get puedeCrearEncuesta {
    if (_usuario == null || _usuario!['rol'] == null) return false;

    final permisos = _usuario!['rol']['permisos'] as List? ?? [];
    return permisos.any(
      (p) => p['recurso'] == 'encuesta' && p['accion'] == 'crear',
    );
  }

  bool _esUsuarioPermitido(Map<String, dynamic>datosUsuario){
    final rolData = datosUsuario['rol'];
    String nombreRol = 'sin rol';

    if (rolData is Map) {
      nombreRol = rolData['nombre_rol']?.toString().toLowerCase() ?? 'sin rol';
    }

    //Traer el estado
    final estado = datosUsuario['estado_usuario']?.toString().toLowerCase() ?? 'inactivo';

    //Regla
    if (nombreRol == 'usuario' || estado == 'suspendido') {
      return false;
    }

    return true;
  }
}
