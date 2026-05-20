import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static final SecureStorageService _instance =
      SecureStorageService._internal();
  factory SecureStorageService() => _instance;
  SecureStorageService._internal();

  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<void> saveToken(String token) async =>
      _storage.write(key: 'access_token', value: token);

  Future<String?> getToken() async =>
      _storage.read(key: 'access_token');

  Future<void> saveUser(Map<String, dynamic> user) async =>
      _storage.write(key: 'user', value: jsonEncode(user));

  Future<Map<String, dynamic>?> getUser() async {
    final data = await _storage.read(key: 'user');
    return data != null ? jsonDecode(data) : null;
  }

  Future<bool> isAuthenticated() async =>
      (await getToken()) != null;

  Future<void> clearAll() async => _storage.deleteAll();
}