import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:frontend_flutter/features/alertas/data/models/alerta_model.dart';
import 'package:frontend_flutter/core/services/secure_storage_service.dart';
import 'package:http/http.dart' as http;

enum AlertaStatus { idle, loading, success, error }

class AlertaProvider extends ChangeNotifier {
  final _storage = SecureStorageService();

  List<AlertaModel> _alertas = [];
  AlertaStatus _status = AlertaStatus.idle;
  String _mensaje = '';
  int _noVistas = 0;

  // Último idEncuesta que intentó notificar y falló → para reintento
  String? _idEncuestaConError;

  List<AlertaModel> get alertas => _alertas;
  AlertaStatus get status => _status;
  String get mensaje => _mensaje;
  bool get isLoading => _status == AlertaStatus.loading;
  int get noVistas => _noVistas;
  String? get idEncuestaConError => _idEncuestaConError;

  String get _baseUrl => dotenv.env['API_BASE_URL'] ?? 'http://10.0.2.2:8080';

  // ── Cargar alertas ────────────────────────────────────────────
  Future<void> cargarAlertas() async {
    _status = AlertaStatus.loading;
    notifyListeners();

    try {
      final token = await _storage.getToken();
      final response = await http.get(
        Uri.parse('$_baseUrl/alertas'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _alertas = data
            .map((e) => AlertaModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        // Badge: alertas notificadas no vistas (supervisor/admin)
        // o alertas propias no notificadas (encuestador)
        _noVistas = _alertas.where((a) => !a.visto).length;
        _status = AlertaStatus.idle;
      } else {
        _setError('Error al cargar alertas: ${response.statusCode}');
      }
    } catch (e) {
      _setError('Error de conexión: $e');
    }
    notifyListeners();
  }

  // ── Notificar alerta por ID ───────────────────────────────────
  Future<({bool ok, String mensaje})> notificarAlerta(int idAlerta) async {
    try {
      final token = await _storage.getToken();
      final response = await http.post(
        Uri.parse('$_baseUrl/alertas/$idAlerta/notificar'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        _actualizarAlertaLocal(idAlerta, notificado: true);
        return (ok: true, mensaje: data['mensaje'] as String? ?? 'Alerta enviada');
      } else {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final msg = body['message'] as String? ?? 'Error al notificar';
        return (ok: false, mensaje: msg);
      }
    } catch (e) {
      return (ok: false, mensaje: 'Error de conexión: $e');
    }
  }

  // ── Notificación automática al terminar encuesta (encuestador) ─
  // Retorna ok=true si la alerta se envió, ok=false si hubo error
  Future<({bool ok, String mensaje})> notificarPorEncuesta(String idEncuesta) async {
    // Recarga para obtener la alerta recién creada
    await cargarAlertas();

    final alerta = _alertas
        .where((a) => a.idEncuesta == idEncuesta && !a.notificado)
        .firstOrNull;

    if (alerta == null) {
      // Puede que el backend ya la marcó como notificada automáticamente
      final yaNotificada = _alertas
          .where((a) => a.idEncuesta == idEncuesta && a.notificado)
          .firstOrNull;
      if (yaNotificada != null) {
        _idEncuestaConError = null;
        return (ok: true, mensaje: 'Alerta enviada al supervisor');
      }
      _idEncuestaConError = idEncuesta;
      return (ok: false, mensaje: 'No se encontró alerta para esta encuesta');
    }

    final resultado = await notificarAlerta(alerta.idAlerta);
    if (resultado.ok) {
      _idEncuestaConError = null;
    } else {
      _idEncuestaConError = idEncuesta;
    }
    return resultado;
  }

  // ── Reintentar notificación fallida ───────────────────────────
  Future<({bool ok, String mensaje})> reintentarNotificacion() async {
    if (_idEncuestaConError == null) {
      return (ok: false, mensaje: 'No hay notificación pendiente');
    }
    return notificarPorEncuesta(_idEncuestaConError!);
  }

  // ── Marcar alerta como vista (supervisor/admin) ───────────────
  Future<void> marcarVisto(int idAlerta) async {
    try {
      final token = await _storage.getToken();
      await http.patch(
        Uri.parse('$_baseUrl/alertas/$idAlerta/visto'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      _actualizarAlertaLocal(idAlerta, visto: true);
    } catch (_) {
      // Fallo silencioso — la UI ya marcó como vista optimistamente
    }
  }

  // ── Helpers internos ──────────────────────────────────────────
  void _actualizarAlertaLocal(int idAlerta, {bool? notificado, bool? visto}) {
    final idx = _alertas.indexWhere((a) => a.idAlerta == idAlerta);
    if (idx == -1) return;
    final v = _alertas[idx];
    _alertas[idx] = AlertaModel(
      idAlerta: v.idAlerta,
      nivel: v.nivel,
      mensaje: v.mensaje,
      visto: visto ?? v.visto,
      notificado: notificado ?? v.notificado,
      notificadoPor: v.notificadoPor,
      notificadoAt: notificado == true ? DateTime.now() : v.notificadoAt,
      createdAt: v.createdAt,
      idEncuesta: v.idEncuesta,
      nombreEncuestado: v.nombreEncuestado,
      apellidoEncuestado: v.apellidoEncuestado,
      valorIpif: v.valorIpif,
      clasificacion: v.clasificacion,
      nombreUsuario: v.nombreUsuario,
      nombreRegion: v.nombreRegion,
    );
    _noVistas = _alertas.where((a) => !a.visto).length;
    notifyListeners();
  }

  void _setError(String msg) {
    _status = AlertaStatus.error;
    _mensaje = msg;
  }

  void resetStatus() {
    _status = AlertaStatus.idle;
    _mensaje = '';
    notifyListeners();
  }
}