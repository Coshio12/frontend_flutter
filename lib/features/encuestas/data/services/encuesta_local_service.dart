import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class EncuestaLocalService {
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'encuestas_offline.db');
    return openDatabase(
      path,
      version: 2,                          // ← versión incrementada
      onCreate: (db, _) => _crearTabla(db),
      onUpgrade: (db, oldV, newV) async {
        if (oldV < 2) {
          await db.execute('DROP TABLE IF EXISTS encuestas_pendientes');
          await _crearTabla(db);
        }
      },
    );
  }

  Future<void> _crearTabla(Database db) async {
    await db.execute('''
      CREATE TABLE encuestas_pendientes (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        datos           TEXT    NOT NULL,
        nombre          TEXT    NOT NULL,
        apellido        TEXT    NOT NULL,
        ci              TEXT    NOT NULL,
        created_at      TEXT    NOT NULL
      )
    ''');
  }

  // Guarda con los campos de búsqueda separados
  Future<void> guardarPendiente(Map<String, dynamic> encuesta) async {
    final db = await database;
    await db.insert('encuestas_pendientes', {
      'datos':      jsonEncode(encuesta),
      'nombre':     (encuesta['nombre_encuestado']   ?? '').toString(),
      'apellido':   (encuesta['apellido_encuestado'] ?? '').toString(),
      'ci':         (encuesta['ci_encuestado']       ?? '').toString(),
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // Retorna como lista de mapas con estructura igual al backend
  Future<List<Map<String, dynamic>>> getPendientes() async {
    final db   = await database;
    final rows = await db.query(
      'encuestas_pendientes',
      orderBy: 'created_at DESC',
    );
    return rows.map((r) {
      final datos = jsonDecode(r['datos'] as String) as Map<String, dynamic>;
      return {
        ...datos,
        '_local_id':      r['id'],
        'estado_encuesta': 'pendiente',   // ← estado visible en UI
        'created_at':     r['created_at'],
        'valor_ipif':     null,
        'clasificacion':  null,
        '_es_local':      true,           // ← flag para distinguir del backend
      };
    }).toList();
  }

  // Solo los datos para enviar al backend (sin campos _local)
  Future<List<Map<String, dynamic>>> getDatosParaEnviar() async {
    final db   = await database;
    final rows = await db.query('encuestas_pendientes');
    return rows
        .map((r) => jsonDecode(r['datos'] as String) as Map<String, dynamic>)
        .toList();
  }

  Future<void> limpiarPendientes() async {
    final db = await database;
    await db.delete('encuestas_pendientes');
  }

  Future<int> countPendientes() async {
    final db     = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM encuestas_pendientes',
    );
    return result.first['count'] as int;
  }
}