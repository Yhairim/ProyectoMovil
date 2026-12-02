import 'package:proyecto/core/database/database_helper.dart';
import 'package:proyecto/features/users/models/user_model.dart';
import 'package:proyecto/features/events/models/event_model.dart';

class EventService {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<List<EventModel>> getEvents() async {
    final db = await _databaseHelper.database;
    final rows = await db.query('events', orderBy: 'date_iso ASC');
    return rows.map(EventModel.fromMap).toList();
  }

  Future<int> saveEvent({
    required EventModel event,
    required String requesterRole,
  }) async {
    _requireEventManager(requesterRole);
    final db = await _databaseHelper.database;
    final values = event.toMap()..remove('created_at');
    if (event.id == null) {
      values.remove('id');
      values['created_at'] = DateTime.now().toIso8601String();
      return db.insert('events', values);
    }
    values.remove('created_by');
    return db.update('events', values, where: 'id = ?', whereArgs: [event.id]);
  }

  Future<int> deleteEvent({
    required int id,
    required String requesterRole,
  }) async {
    _requireEventManager(requesterRole);
    final db = await _databaseHelper.database;
    return db.delete('events', where: 'id = ?', whereArgs: [id]);
  }

  void _requireEventManager(String role) {
    if (role != UserRoles.administrator &&
        role != UserRoles.authenticatedUser) {
      throw StateError('Este tipo de usuario no puede modificar eventos.');
    }
  }
}
