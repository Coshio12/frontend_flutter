import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:frontend_flutter/core/services/secure_storage_service.dart';
import 'encuesta_local_service.dart';

class EncuestaSyncService {
  final _localService = EncuestaLocalService();
  final _storage      = SecureStorageService();

  String get _baseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://10.0.2.2:8080';

  // ── GPS ──────────────────────────────────────────────────────────
  Future<Position> obtenerUbicacion() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('El GPS está desactivado. Actívalo para continuar.');
    }
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Permiso de ubicación denegado.');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Permiso de ubicación denegado permanentemente. '
        'Habilítalo desde la configuración.',
      );
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }

  // ── Conexión ─────────────────────────────────────────────────────
  Future<bool> tieneInternet() async {
    final result = await Connectivity().checkConnectivity();
    return result.first != ConnectivityResult.none;
  }

  // ── Guardar localmente SIEMPRE — sin envío automático ────────────
  Future<void> guardarLocal(Map<String, dynamic> datos) async {
    await _localService.guardarPendiente(datos);
  }

  // ── Enviar al servidor (llamado manualmente por el usuario) ──────
  Future<Map<String, int>> sincronizarPendientes() async {
    if (!await tieneInternet()) {
      return {
        'sincronizadas': 0,
        'pendientes':    await _localService.countPendientes(),
      };
    }

    final pendientes = await _localService.getDatosParaEnviar();
    if (pendientes.isEmpty) return {'sincronizadas': 0, 'pendientes': 0};

    final token    = await _storage.getToken();
    final response = await http.post(
      Uri.parse('$_baseUrl/encuestas/sincronizar'),
      headers: {
        'Content-Type':  'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'encuestas': pendientes}),
    );

    debugPrint('=== SYNC STATUS: ${response.statusCode}');
    debugPrint('=== SYNC BODY: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      final result = jsonDecode(response.body);
      await _localService.limpiarPendientes();
      return {
        'sincronizadas': result['sincronizadas'] as int,
        'pendientes':    0,
      };
    }

    return {
      'sincronizadas': 0,
      'pendientes':    pendientes.length,
    };
  }

  // ── Enviar una sola encuesta online ──────────────────────────────
  Future<bool> enviarAlServidor(Map<String, dynamic> datos) async {
    final token    = await _storage.getToken();
    final response = await http.post(
      Uri.parse('$_baseUrl/encuestas'),
      headers: {
        'Content-Type':  'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(datos),
    );

    debugPrint('=== ENVIO STATUS: ${response.statusCode}');
    debugPrint('=== ENVIO BODY: ${response.body}');

    return response.statusCode == 200 || response.statusCode == 201;
  }
}