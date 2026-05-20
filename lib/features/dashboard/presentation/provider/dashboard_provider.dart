import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:frontend_flutter/core/services/secure_storage_service.dart';
import 'package:http/http.dart' as http;

class DashboardMetricas {
  final int    totalEncuestas;
  final int    encuestasPendientes;
  final double promedioIpif;
  final int    adecuadas;
  final int    moderadas;
  final int    criticas;
  final int    bajas;
  final List<Map<String, dynamic>> recientes;
  final List<Map<String, dynamic>> ubicaciones;

  DashboardMetricas({
    required this.totalEncuestas,
    required this.encuestasPendientes,
    required this.promedioIpif,
    required this.adecuadas,
    required this.moderadas,
    required this.criticas,
    required this.bajas,
    required this.recientes,
    required this.ubicaciones,
  });

  // Calcula localmente desde el historial
  factory DashboardMetricas.fromHistorial(
    List<Map<String, dynamic>> backend,
    int pendientes,
  ) {
    int adecuadas = 0, moderadas = 0, criticas = 0, bajas = 0;
    double sumaIpif = 0;
    int conIpif = 0;

    for (final e in backend) {
      final clf = e['clasificacion'] as String? ?? '';
      switch (clf) {
        case 'adecuadas': adecuadas++; break;
        case 'moderadas': moderadas++; break;
        case 'criticas':  criticas++;  break;
        case 'bajas':     bajas++;     break;
      }
      final v = double.tryParse('${e['valor_ipif'] ?? ''}');
      if (v != null) { sumaIpif += v; conIpif++; }
    }

    // Filtra solo encuestas con coordenadas
    final ubicaciones = backend.where((e) {
      final lat = double.tryParse('${e['latitud'] ?? ''}');
      final lng = double.tryParse('${e['longitud'] ?? ''}');
      return lat != null && lng != null && lat != 0 && lng != 0;
    }).toList();

    return DashboardMetricas(
      totalEncuestas:      backend.length,
      encuestasPendientes: pendientes,
      promedioIpif:        conIpif > 0 ? sumaIpif / conIpif : 0,
      adecuadas:  adecuadas,
      moderadas:  moderadas,
      criticas:   criticas,
      bajas:      bajas,
      recientes:  backend.take(5).toList(),
      ubicaciones: ubicaciones,
    );
  }
}

enum DashboardStatus { idle, loading, error }

class DashboardProvider extends ChangeNotifier {
  final _storage = SecureStorageService();

  DashboardStatus    _status   = DashboardStatus.idle;
  DashboardMetricas? _metricas;
  String             _usuario  = '';

  DashboardStatus    get status   => _status;
  DashboardMetricas? get metricas => _metricas;
  bool               get isLoading => _status == DashboardStatus.loading;
  String             get usuario  => _usuario;

  String get _baseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://10.0.2.2:8080';

  Future<void> cargar() async {
    _status = DashboardStatus.loading;
    notifyListeners();

    try {
      final token = await _storage.getToken();

      // Carga usuario y encuestas en paralelo
      final results = await Future.wait([
        http.get(
          Uri.parse('$_baseUrl/auth/me'),
          headers: {
            'Content-Type':  'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
        http.get(
          Uri.parse('$_baseUrl/encuestas/mis-encuestas'),
          headers: {
            'Content-Type':  'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      ]);

      final resMe         = results[0];
      final resEncuestas  = results[1];

      if (resMe.statusCode == 200) {
        final userData = jsonDecode(resMe.body) as Map<String, dynamic>;
        _usuario = userData['nombre_usuario'] as String? ?? 'Usuario';
      }

      List<Map<String, dynamic>> backend = [];
      if (resEncuestas.statusCode == 200) {
        final List<dynamic> data = jsonDecode(resEncuestas.body);
        backend = data.map((e) => Map<String, dynamic>.from(e)).toList();
      }

      _metricas = DashboardMetricas.fromHistorial(backend, 0);
      _status   = DashboardStatus.idle;
      notifyListeners();
    } catch (e) {
      _status = DashboardStatus.error;
      notifyListeners();
    }
  }
}