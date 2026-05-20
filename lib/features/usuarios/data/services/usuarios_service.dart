import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:frontend_flutter/core/services/secure_storage_service.dart';
import 'package:http/http.dart' as http;

class UsuariosService {
  final _storage = SecureStorageService();

  String get _baseUrl =>
    dotenv.env['API_BASE_URL'] ?? '';
  
  Future<Map<String, String>> get _headers async {
    final token = await _storage.getToken();
    return {
      'Content-type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<Map<String, dynamic>>> getUsuariosPorRegion() async{
    final response = await http.get(
      Uri.parse('$_baseUrl/usuarios/mi-region'),
      headers: await _headers,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    throw Exception('Error ${response.statusCode}: ${response.body}');
  }

  Future<List<Map<String, dynamic>>> getRoles() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/usuarios/roles'),
      headers: await _headers,
    );

    if (response.statusCode== 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    throw Exception('Error al cargar roles: ${response.statusCode}');
  }

  Future<Map<String,dynamic>> cambiarEstado(
    String idUsuario,
    String estado,
  ) async {
    final response = await http.patch(
      Uri.parse('$_baseUrl/usuarios/$idUsuario/estado'),
      headers: await _headers,
      body: jsonEncode({'estado': estado}),
    );
    if (response.statusCode == 200) {
      return Map<String,dynamic>.from(jsonDecode(response.body));
    }
    throw Exception('Error al cambiar el estado: ${response.body}');
  }

  Future<Map<String, dynamic>> cambiarRol(
    String idUsuario,
    int idRol,
  ) async {
    final response = await http.patch(
      Uri.parse('$_baseUrl/usuarios/$idUsuario/rol'),
      headers: await _headers,
      body: jsonEncode(
        {'id_rol': idRol}
      ),
    );
    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(response.body));
    }
    throw Exception('Error al cambiar rol: ${response.body}');
  }
}