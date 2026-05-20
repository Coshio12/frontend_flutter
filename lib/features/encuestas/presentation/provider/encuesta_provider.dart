import 'package:flutter/material.dart';
import 'package:frontend_flutter/features/encuestas/data/services/encuesta_local_service.dart';
import 'package:frontend_flutter/features/encuestas/data/services/encuesta_sync_service.dart';
import 'package:frontend_flutter/core/services/secure_storage_service.dart';
import 'package:frontend_flutter/features/models/pregunta_model.dart';
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

enum EncuestaStatus { idle, loading, success, error }

class EncuestaProvider extends ChangeNotifier {
  final _syncService = EncuestaSyncService();
  final _localService = EncuestaLocalService();
  final _storage = SecureStorageService();

  List<Map<String, dynamic>> _encuestas = [];
  List<Map<String, dynamic>> get encuestas => _encuestas;

  EncuestaStatus _status = EncuestaStatus.idle;
  String _mensaje = '';
  int _pendientes = 0;
  bool _ultimoEnvioOffline = false;

  String? _rolActual;
  String? _regionActual;

  List<Map<String, dynamic>> _historialBackend = [];
  List<Map<String, dynamic>> _historialLocal = [];

  List<PreguntaModel> _preguntas = [];
  Map<int, bool> _respuestasActuales = {};

  String _textoBusqueda = '';

  EncuestaStatus get status => _status;
  String get mensaje => _mensaje;
  int get pendientes => _pendientes;
  bool get ultimoEnvioFueOffline => _ultimoEnvioOffline;
  bool get isLoading => _status == EncuestaStatus.loading;
  List<PreguntaModel> get preguntas => _preguntas;
  Map<int, bool> get respuestasActuales => _respuestasActuales;
  String get textoBusqueda => _textoBusqueda;

  List<Map<String, dynamic>> get historial {
    final combinado = [..._historialLocal, ..._historialBackend];
    if (_textoBusqueda.isEmpty) return combinado;

    final query = _textoBusqueda.toLowerCase();
    return combinado.where((e) {
      final nombre = '${e['nombre_encuestado'] ?? ''}'.toLowerCase();
      final apellido = '${e['apellido_encuestado'] ?? ''}'.toLowerCase();
      final ci = '${e['ci_encuestado'] ?? ''}'.toLowerCase();
      final fecha = '${e['created_at'] ?? ''}'.toLowerCase();
      return nombre.contains(query) ||
          apellido.contains(query) ||
          ci.contains(query) ||
          fecha.contains(query);
    }).toList();
  }

  Map<String, List<PreguntaModel>> get preguntasPorDimension {
    final Map<String, List<PreguntaModel>> agrupadas = {};
    for (final p in _preguntas) {
      agrupadas.putIfAbsent(p.nombreDimension, () => []).add(p);
    }
    return agrupadas;
  }

  bool get todasRespondidas =>
      _preguntas.isNotEmpty &&
      _preguntas.every((p) => _respuestasActuales.containsKey(p.idPregunta));

  // 🎯 CORRECCIÓN: Nombre exacto de tu variable .env
  String get _baseUrl => dotenv.env['API_BASE_URL'] ?? 'http://10.0.2.2:8080';

  void buscar(String texto) {
    _textoBusqueda = texto;
    notifyListeners();
  }

  void limpiarBusqueda() {
    _textoBusqueda = '';
    notifyListeners();
  }

  Future<void> inicializar() async {
    await Future.wait([cargarHistorialLocal(), cargarHistorialBackend()]);
    await cargarPendientes();
  }

  Future<void> refrescar() async {
    _status = EncuestaStatus.loading;
    notifyListeners();

    try {
      await Future.wait([
        cargarHistorialLocal(),
        cargarHistorialBackend(rol: _rolActual, regionUsuario: _regionActual),
      ]);
      await cargarPendientes();

      _status = EncuestaStatus.success;
      notifyListeners();

      Future.delayed(const Duration(seconds: 1), () {
        _status = EncuestaStatus.idle;
        notifyListeners();
      });
    } catch (e) {
      _status = EncuestaStatus.error;
      _mensaje = 'Error al actualizar los datos';
      notifyListeners();
    }
  }

  // 🎯 CORRECCIÓN: Método exacto de tu EncuestaLocalService
  Future<void> cargarHistorialLocal() async {
    _historialLocal = await _localService.getPendientes();
    _encuestas = [..._historialLocal, ..._historialBackend];
    notifyListeners();
  }

  Future<void> cargarHistorialBackend({
  String? rol,
  String? regionUsuario,
}) async {
  try {
    final token = await _storage.getToken();
    if (token == null) return;

    if (rol != null) _rolActual = rol;
    if (regionUsuario != null) _regionActual = regionUsuario;

    final rolEfectivo = (_rolActual ?? '').toLowerCase();

    final endpoint =
        (rolEfectivo.contains('supervisor') || rolEfectivo.contains('admin'))
        ? '/encuestas'
        : '/encuestas/mis-encuestas';

    final response = await http.get(
      Uri.parse('$_baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      
      // El backend ya aplica la política ABAC correctamente
      // No filtramos nada aquí
      _historialBackend = data
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      _encuestas = [..._historialLocal, ..._historialBackend];
      _mensaje = '';
      notifyListeners();
    } else {
      _setError('Error backend: ${response.statusCode}');
    }
  } catch (e) {
    _setError('Error de conexión historial: $e');
  }
}

  Future<void> cargarEncuestasPorRol(
    String rolUsuarioLogueado,
    String idRegionUsuario,
  ) async {
    _status = EncuestaStatus.loading;
    notifyListeners();

    await cargarHistorialLocal();
    await cargarHistorialBackend(
      rol: rolUsuarioLogueado,
      regionUsuario: idRegionUsuario,
    );
    await cargarPendientes();

    _status = EncuestaStatus.success;
    notifyListeners();
  }

  Future<void> cargarPreguntas() async {
    _setLoading();
    try {
      final token = await _storage.getToken();
      final response = await http.get(
        Uri.parse('$_baseUrl/preguntas'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _preguntas = data
            .map((e) => PreguntaModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        _respuestasActuales = {};
        _status = EncuestaStatus.idle;
        notifyListeners();
      } else {
        _setError('Error al cargar preguntas: ${response.statusCode}');
      }
    } catch (e) {
      _setError('Sin conexión — no se pudieron cargar las preguntas');
    }
  }

  void responder(int idPregunta, bool valor) {
    _respuestasActuales[idPregunta] = valor;
    notifyListeners();
  }

  // 🎯 CORRECCIÓN: Método exacto de tu EncuestaLocalService
  Future<void> cargarPendientes() async {
    _pendientes = await _localService.countPendientes();
    notifyListeners();
  }

  // 🎯 CORRECCIÓN COMPLETA DE PROCESO GUARDADO UTILIZANDO SINC_SERVICE DIRECTO
  Future<bool> procesoGuardado({
  required String nombre,
  required String apellido,
  required String ci,
  double? latitudManual,
  double? longitudManual,
}) async {
  if (!todasRespondidas) {
    _setError('Debes responder todas las preguntas');
    return false;
  }

  _setLoading();
  try {
    double lat, lng;

    if (latitudManual != null &&
        longitudManual != null &&
        (latitudManual != 0 || longitudManual != 0)) {
      lat = latitudManual;
      lng = longitudManual;
    } else {
      try {
        final position = await _syncService.obtenerUbicacion();
        lat = position.latitude;
        lng = position.longitude;
      } catch (_) {
        lat = 0;
        lng = 0;
      }
    }

    final respuestasPayload = _respuestasActuales.entries
        .map((e) => {'id_pregunta': e.key, 'respuesta': e.value})
        .toList();

    final datos = {
      'nombre_encuestado': nombre,
      'apellido_encuestado': apellido,
      'ci_encuestado': ci,
      'latitud': lat,
      'longitud': lng,
      'respuestas': respuestasPayload,
    };

    // Intenta enviar directo al backend primero
    try {
      final token = await _storage.getToken();
      final response = await http.post(
        Uri.parse('$_baseUrl/encuestas'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(datos),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 201) {
        _ultimoEnvioOffline = false;
        _respuestasActuales = {};

        await cargarHistorialBackend(rol: _rolActual, regionUsuario: _regionActual);
        await cargarPendientes();

        _setSuccess('✓ Encuesta guardada correctamente');
        return true;
      }
    } catch (_) {
      // Sin conexión — cae al guardado local
    }

    // Fallback: guardar localmente
    await _syncService.guardarLocal(datos);
    _ultimoEnvioOffline = true;
    _respuestasActuales = {};

    await cargarHistorialLocal();
    await cargarPendientes();

    _setSuccess('⏳ Encuesta guardada localmente');
    return true;

  } catch (e) {
    _setError('$e');
    return false;
  }
}

  // ── Sincronizar Pendientes Reutilizando Parámetros ───────────────
  Future<void> sincronizarPendientes() async {
    _setLoading();
    try {
      final resultado = await _syncService.sincronizarPendientes();

      await cargarHistorialLocal();
      await cargarHistorialBackend(
        rol: _rolActual,
        regionUsuario: _regionActual,
      );
      await cargarPendientes();

      _ultimoEnvioOffline = false;
      
      // 🎯 CORRECCIÓN DE WARNINGS: Aquí se consume de forma correcta la variable resultado
      _setSuccess(
        '✓ Sincronizadas: ${resultado['sincronizadas']} | '
        'Pendientes: ${resultado['pendientes']}',
      );
    } catch (e) {
      _setError('Error al sincronizar: $e');
    }
  }

  void _setLoading() {
    _status = EncuestaStatus.loading;
    _mensaje = '';
    notifyListeners();
  }

  void _setSuccess(String msg) {
    _status = EncuestaStatus.success;
    _mensaje = msg;
    notifyListeners();
  }

  void _setError(String msg) {
    _status = EncuestaStatus.error;
    _mensaje = msg;
    notifyListeners();
  }

  void resetStatus() {
    _status = EncuestaStatus.idle;
    _mensaje = '';
    notifyListeners();
  }

  void limpiarDatos() {
    _encuestas = [];
    _historialBackend = [];
    _respuestasActuales = {};
    _pendientes = 0;
    _rolActual = null;
    _regionActual = null;
    _status = EncuestaStatus.idle;
    _mensaje = '';
    _ultimoEnvioOffline = false;
    notifyListeners();
  }
}