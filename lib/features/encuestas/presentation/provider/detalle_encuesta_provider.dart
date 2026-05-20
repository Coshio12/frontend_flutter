import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:frontend_flutter/core/services/secure_storage_service.dart';
import 'package:frontend_flutter/features/models/pregunta_model.dart';

enum DetalleStatus { idle, loading, saving, success, error }

class DetalleEncuestaProvider extends ChangeNotifier {
  final _storage = SecureStorageService();

  DetalleStatus _status = DetalleStatus.idle;
  String _mensaje = '';

  // Datos de la encuesta
  Map<String, dynamic> _encuesta = {};

  // Preguntas del backend con sus respuestas actuales
  List<PreguntaModel> _preguntas = [];

  // Mapa editable: id_pregunta → respuesta actual (viene del backend)
  Map<int, bool> _respuestasEditadas = {};

  // Snapshot de las respuestas originales para detectar cambios
  Map<int, bool> _respuestasOriginales = {};

  // Getters
  DetalleStatus get status => _status;
  String get mensaje => _mensaje;
  bool get isLoading => _status == DetalleStatus.loading;
  bool get isSaving => _status == DetalleStatus.saving;
  Map<String, dynamic> get encuesta => _encuesta;
  List<PreguntaModel> get preguntas => _preguntas;
  Map<int, bool> get respuestasEditadas => _respuestasEditadas;

  bool get hayCambios {
    for (final entry in _respuestasEditadas.entries) {
      if (_respuestasOriginales[entry.key] != entry.value) return true;
    }
    return false;
  }

  Map<String, List<PreguntaModel>> get preguntasPorDimension {
    final Map<String, List<PreguntaModel>> agrupadas = {};
    for (final p in _preguntas) {
      agrupadas.putIfAbsent(p.nombreDimension, () => []).add(p);
    }
    return agrupadas;
  }

  String get _baseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://10.0.2.2:8080';

  // ── Cargar encuesta + preguntas + respuestas ─────────────────
  Future<void> cargar(Map<String, dynamic> encuestaData) async {
    _encuesta = encuestaData;
    _status = DetalleStatus.loading;
    _mensaje = '';
    notifyListeners();

    try {
      final token = await _storage.getToken();

      // 1. Cargar todas las preguntas con sus dimensiones
      final resPregunta = await http.get(
        Uri.parse('$_baseUrl/preguntas'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (resPregunta.statusCode != 200) {
        _setError('No se pudieron cargar las preguntas');
        return;
      }

      final listaPregunta = jsonDecode(resPregunta.body) as List<dynamic>;
      _preguntas = listaPregunta
          .map((e) => PreguntaModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      // 2. Cargar las respuestas de ESTA encuesta
      final idEncuesta = encuestaData['id_encuesta'] as String;
      final resRespuestas = await http.get(
        Uri.parse('$_baseUrl/encuestas/$idEncuesta/respuestas'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (resRespuestas.statusCode == 200) {
        final listaRespuestas =
            jsonDecode(resRespuestas.body) as List<dynamic>;

        // FIX: parsear bool de forma segura — PostgreSQL puede devolver
        // el valor como bool nativo o como String ("true"/"false")
        _respuestasEditadas = {};
        for (final r in listaRespuestas) {
          final idPregunta = r['id_pregunta'] as int;
          final raw = r['respuesta'];
          final respuesta = _parseBool(raw);
          _respuestasEditadas[idPregunta] = respuesta;
        }

        // Guarda snapshot original
        _respuestasOriginales = Map.from(_respuestasEditadas);
      }

      _status = DetalleStatus.idle;
      notifyListeners();
    } catch (e) {
      _setError('Error al cargar detalle: $e');
    }
  }

  // ── Cambiar una respuesta localmente ─────────────────────────
  void cambiarRespuesta(int idPregunta, bool valor) {
    _respuestasEditadas[idPregunta] = valor;
    notifyListeners();
  }

  // ── Guardar cambios en el backend ────────────────────────────
  Future<bool> guardarCambios() async {
  if (!hayCambios) return true;

  _status = DetalleStatus.saving;
  _mensaje = '';
  notifyListeners();

  try {
    final token = await _storage.getToken();
    if (token == null) throw 'Token no encontrado';

    final idEncuesta = _encuesta['id_encuesta'] ?? _encuesta['id'];

    // Manda TODAS las respuestas, no solo las modificadas
    // porque el backend hace DELETE + INSERT de todas
    final todasLasRespuestas = _respuestasEditadas.entries
        .map((e) => {'id_pregunta': e.key, 'respuesta': e.value})
        .toList();

    final response = await http.patch(
      Uri.parse('$_baseUrl/encuestas/$idEncuesta/respuestas'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'respuestas': todasLasRespuestas}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      _respuestasOriginales = Map.from(_respuestasEditadas);
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      _encuesta = {..._encuesta, ...data};
      _setSuccess('Respuestas actualizadas correctamente');
      return true;
    } else {
      _setError('Error al guardar: ${response.statusCode} - ${response.body}');
      return false;
    }
  } catch (e) {
    _setError('Error de conexión: $e');
    return false;
  }
}

  // ── Reset ─────────────────────────────────────────────────────
  void resetStatus() {
    _status = DetalleStatus.idle;
    _mensaje = '';
    notifyListeners();
  }

  // ── Helper: parsear bool de forma segura ─────────────────────
  // PostgreSQL via http puede devolver bool nativo o String
  bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is String) return value.toLowerCase() == 'true';
    if (value is int) return value != 0;
    return false;
  }

  void _setError(String msg) {
    _status = DetalleStatus.error;
    _mensaje = msg;
    notifyListeners();
  }

  void _setSuccess(String msg) {
    _status = DetalleStatus.success;
    _mensaje = msg;
    notifyListeners();
  }
  
}