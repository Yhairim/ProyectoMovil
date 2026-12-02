class UserRoles {
  static const administrator = 'admin';
  static const authenticatedUser = 'authenticated_user';
  static const eventAssistant = 'event_assistant';

  static const values = [administrator, authenticatedUser, eventAssistant];

  static String label(String role) => switch (role) {
    administrator => 'Administrador',
    authenticatedUser => 'Usuario autenticado',
    eventAssistant => 'Asistente de evento',
    _ => 'Usuario',
  };

}

class UserModel {
  const UserModel({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.role,
    this.isActive = true,
  });

  final int? id;
  final String firstName;
  final String lastName;
  final String role;
  final bool isActive;

  String get fullName => '$firstName $lastName'.trim();

  factory UserModel.fromDatabase(Map<String, dynamic> map) => UserModel(
    id: map['id'] as int,
    firstName: map['first_name'] as String,
    lastName: map['last_name'] as String,
    role: map['role'] as String,
    isActive: (map['is_active'] as int) == 1,
  );
}
