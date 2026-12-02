import 'package:sqflite/sqflite.dart';

import 'package:proyecto/core/database/database_helper.dart';
import 'package:proyecto/features/auth/services/password_hasher.dart';
import 'package:proyecto/features/users/models/user_model.dart';

class UserService {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<bool> hasAdministrator() async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM users WHERE role = ? AND is_active = 1',
      [UserRoles.administrator],
    );
    return (result.first['total'] as int) > 0;
  }

  Future<List<UserModel>> getUsers({required String requesterRole}) async {
    _requireAdministrator(requesterRole);
    final db = await _databaseHelper.database;
    final rows = await db.query('users', orderBy: 'first_name COLLATE NOCASE');
    return rows.map(UserModel.fromDatabase).toList();
  }

  Future<UserModel> createInitialAdministrator({
    required String firstName,
    required String lastName,
    required String password,
  }) async {
    if (await hasAdministrator()) {
      throw StateError('Ya existe una cuenta de administrador.');
    }
    _validatePassword(password);
    return _insertUser(
      firstName: firstName,
      lastName: lastName,
      password: password,
      role: UserRoles.administrator,
    );
  }

  Future<UserModel> createUser({
    required String requesterRole,
    required String firstName,
    required String lastName,
    required String password,
    required String role,
  }) async {
    _requireAdministrator(requesterRole);
    _validatePassword(password);
    if (!UserRoles.values.contains(role)) {
      throw ArgumentError.value(role, 'role', 'Tipo de usuario no válido.');
    }
    return _insertUser(
      firstName: firstName,
      lastName: lastName,
      password: password,
      role: role,
    );
  }

  Future<UserModel> _insertUser({
    required String firstName,
    required String lastName,
    required String password,
    required String role,
  }) async {
    final db = await _databaseHelper.database;
    final id = await db.insert('users', {
      'first_name': firstName.trim(),
      'last_name': lastName.trim(),
      'password_hash': PasswordHasher.hash(password),
      'role': role,
      'is_active': 1,
      'created_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.abort);
    return UserModel(
      id: id,
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      role: role,
    );
  }

  Future<UserModel?> authenticateLocal(String fullName, String password) async {
    final db = await _databaseHelper.database;
    final requestedName = _normalizeName(fullName);
    final rows = await db.query('users', where: 'is_active = 1');
    for (final row in rows) {
      final user = UserModel.fromDatabase(row);
      if (_normalizeName(user.fullName) != requestedName) continue;
      if (PasswordHasher.verify(password, row['password_hash'] as String)) {
        return user;
      }
    }
    return null;
  }

  String _normalizeName(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), ' ');

  Future<void> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    _validatePassword(newPassword);
    final db = await _databaseHelper.database;
    final rows = await db.query(
      'users',
      where: 'id = ? AND is_active = 1',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty ||
        !PasswordHasher.verify(
          currentPassword,
          rows.first['password_hash'] as String,
        )) {
      throw StateError('La contraseña actual no coincide.');
    }
    await db.update(
      'users',
      {'password_hash': PasswordHasher.hash(newPassword)},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<void> resetPassword({
    required String requesterRole,
    required int userId,
    required String newPassword,
  }) async {
    _requireAdministrator(requesterRole);
    _validatePassword(newPassword);
    final db = await _databaseHelper.database;
    await db.update(
      'users',
      {'password_hash': PasswordHasher.hash(newPassword)},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<void> setActive({
    required String requesterRole,
    required int userId,
    required bool isActive,
  }) async {
    _requireAdministrator(requesterRole);
    final db = await _databaseHelper.database;
    await db.update(
      'users',
      {'is_active': isActive ? 1 : 0},
      where: 'id = ? AND role != ?',
      whereArgs: [userId, UserRoles.administrator],
    );
  }

  void _requireAdministrator(String role) {
    if (role != UserRoles.administrator) {
      throw StateError('Solo un administrador puede gestionar cuentas.');
    }
  }

  void _validatePassword(String password) {
    if (password.length < 8) {
      throw ArgumentError('La contraseña debe tener al menos 8 caracteres.');
    }
  }
}
