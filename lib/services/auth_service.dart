import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../data/app_database.dart';
import '../models/user.dart';

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

class AuthService extends ChangeNotifier {
  static const _sessionKey = 'session_user_id';

  AppUser? _user;

  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;

  Future<Database> get _db => AppDatabase.instance.database;

  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_sessionKey);
    if (id == null) return;
    final rows = await (await _db).query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (rows.isEmpty) {
      await prefs.remove(_sessionKey);
      return;
    }
    _user = AppUser.fromMap(rows.first);
    notifyListeners();
  }

  Future<void> register(String name, String email, String password) async {
    final normalized = email.trim().toLowerCase();
    final db = await _db;
    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalized],
    );
    if (existing.isNotEmpty) {
      throw const AuthException('An account with this email already exists');
    }
    final salt = _generateSalt();
    final user = AppUser(
      name: name.trim(),
      email: normalized,
      passwordHash: _hash(password, salt),
      salt: salt,
      createdAt: DateTime.now(),
    );
    final id = await db.insert('users', user.toMap()..remove('id'));
    await _startSession(AppUser.fromMap({...user.toMap(), 'id': id}));
  }

  Future<void> login(String email, String password) async {
    final rows = await (await _db).query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
    );
    if (rows.isEmpty) throw const AuthException('Invalid email or password');
    final user = AppUser.fromMap(rows.first);
    if (_hash(password, user.salt) != user.passwordHash) {
      throw const AuthException('Invalid email or password');
    }
    await _startSession(user);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    _user = null;
    notifyListeners();
  }

  Future<void> deleteAccount(String password) async {
    final user = _user;
    if (user == null) return;
    if (_hash(password, user.salt) != user.passwordHash) {
      throw const AuthException('Incorrect password');
    }
    await (await _db).delete('users', where: 'id = ?', whereArgs: [user.id]);
    await logout();
  }

  Future<void> _startSession(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_sessionKey, user.id!);
    _user = user;
    notifyListeners();
  }

  static String _generateSalt() {
    final random = Random.secure();
    return base64Url.encode(List<int>.generate(16, (_) => random.nextInt(256)));
  }

  static String _hash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();
}
