import 'package:flutter/material.dart';
import 'package:frontend_flutter/features/usuarios/data/services/usuarios_service.dart';

enum UsuariosStatus {idle, loading, success, error}

class UsuariosProvider extends ChangeNotifier{
  final _service = UsuariosService();

  UsuariosStatus _status = UsuariosStatus.idle;
  String _mensaje = '';
  List<Map<String, dynamic>> _usuarios = [];
  List<Map<String, dynamic>> _roles = [];

  UsuariosStatus get status => _status;
  String get mensaje => _mensaje;
  bool get isLoading => _status == UsuariosStatus.loading;
  List<Map<String, dynamic>> get usuarios => _usuarios;
  List<Map<String, dynamic>> get roles => _roles;
  
  //cargar usuarios de la region
  Future<void> cargar(String rolUsuarioLogueado) async { // 1. Recibimos el rol del que está usando la app
  _setLoading();
  try {
    final results = await Future.wait([
      _service.getUsuariosPorRegion(),
      _service.getRoles(),
    ]);

    final List<Map<String, dynamic>> todosLosUsuarios = results[0];
    _roles = results[1];

    // 2. Aplicamos el filtro de jerarquía
    if (rolUsuarioLogueado == 'admin') {
      _usuarios = todosLosUsuarios.where((u){
        final rolDelUsuario = u['rol'];
        String nombreRol = '';
        if (rolDelUsuario is Map) {
          nombreRol = rolDelUsuario['nombre_rol']?.toString().toLowerCase() ?? '';
        }
        return nombreRol != 'admin';
      }).toList();
    } else if (rolUsuarioLogueado == 'supervisor') {
      // El supervisor SOLO ve encuestadores y usuarios
      _usuarios = todosLosUsuarios.where((u){
        final rolDelUsuario = u['rol'];
        String nombreRol = '';
        if (rolDelUsuario is Map) {
          nombreRol = rolDelUsuario['nombre_rol']?.toString().toLowerCase() ?? '';
        }
        return nombreRol == 'encuestador' || nombreRol == 'usuario';
      }).toList();
    } else {
      // Si es admin, ve a todos los que devolvió el servicio
      _usuarios = [];
    }

    _status = UsuariosStatus.idle;
    notifyListeners();
  } catch (e) {
    _setError('Error al cargar los usuarios: $e');
  }
}

  //Cambiar el estado
  Future<bool> cambiarEstado(String idUsuario, String nuevoEstado) async{
    try {
      final actualizado = await _service.cambiarEstado(idUsuario, nuevoEstado);
      final idx = _usuarios.indexWhere(
        (u) => u['id_usuario'] == idUsuario);
      if (idx != -1) {
        _usuarios[idx] = {
          ..._usuarios[idx],
          'estado_usuario': actualizado['estado_usuario'],
        };
        notifyListeners();
      }
      _setSuccess(
        nuevoEstado == 'activo' ? 'Usuario activo correctamente' : 'Usuario suspendido correctamente',
      );
      return true;
    } catch (e) {
      _setError('Error al cambiar el estado: $e');
      return false;
    }
  }

  //Asignar rol
  Future<bool> cambiarRol(String idUsuario, int idRol) async{
    try {
      final actualizado = await _service.cambiarRol(idUsuario, idRol);
      final idx = _usuarios.indexWhere(
        (u) => u['id_usuario'] == idUsuario
      );
      if (idx != -1) {
        _usuarios[idx] = {
          ..._usuarios[idx],
          'rol' : actualizado['rol'],
        };
        notifyListeners();
      }
      _setSuccess('Rol actualizado correctamente');
      return true;
    } catch (e) {
      _setError('Error al cambiar rol: $e');
      return false;
    }
  }

  //Loading
  void _setLoading(){
    _status = UsuariosStatus.loading;
    _mensaje = '';
    notifyListeners();
  }

  //Success
  void _setSuccess(String msg){
    _status = UsuariosStatus.success;
    _mensaje = msg;
    notifyListeners();
  }

  //Error
  void _setError(String msg){
    _status = UsuariosStatus.error;
    _mensaje = msg;
    notifyListeners();
  }

  //Reset
  void resetStatus(){
    _status = UsuariosStatus.idle;
    _mensaje = '';
    notifyListeners();
  }
}