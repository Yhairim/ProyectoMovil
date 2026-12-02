import 'package:flutter/material.dart';

import 'package:proyecto/core/constants/app_colors.dart';
import 'package:proyecto/features/users/models/user_model.dart';
import 'package:proyecto/features/users/services/user_service.dart';
import 'package:proyecto/features/users/screens/create_user_screen.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key, required this.administrator});

  final UserModel administrator;

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final _userService = UserService();
  late Future<List<UserModel>> _users;

  @override
  void initState() {
    super.initState();
    _users = _userService.getUsers(requesterRole: widget.administrator.role);
  }

  void _reload() => setState(
    () => _users = _userService.getUsers(
      requesterRole: widget.administrator.role,
    ),
  );

  Future<void> _addUser() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateUserScreen(administrator: widget.administrator),
      ),
    );
    if (created == true) _reload();
  }

  Future<void> _toggleActive(UserModel user) async {
    if (user.id == null || user.role == UserRoles.administrator) return;
    await _userService.setActive(
      requesterRole: widget.administrator.role,
      userId: user.id!,
      isActive: !user.isActive,
    );
    _reload();
  }

  Future<void> _resetPassword(UserModel user) async {
    if (user.id == null) return;
    final controller = TextEditingController();
    final key = GlobalKey<FormState>();
    final password = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Cambiar contraseña de ${user.firstName}'),
        content: Form(
          key: key,
          child: TextFormField(
            controller: controller,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Nueva contraseña'),
            validator: (value) => value == null || value.length < 8
                ? 'Usa al menos 8 caracteres'
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState!.validate()) {
                Navigator.pop(context, controller.text);
              }
            },
            child: const Text('Actualizar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (password == null) return;
    await _userService.resetPassword(
      requesterRole: widget.administrator.role,
      userId: user.id!,
      newPassword: password,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Contraseña actualizada.')));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Usuarios')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _addUser,
      backgroundColor: AppColors.purple,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.person_add_alt_1),
      label: const Text('Crear usuario'),
    ),
    body: FutureBuilder<List<UserModel>>(
      future: _users,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text('No se pudieron cargar usuarios: ${snapshot.error}'),
          );
        }
        final users = snapshot.data ?? const [];
        if (users.isEmpty) return const Center(child: Text('No hay cuentas.'));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
          itemCount: users.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final user = users[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.cyan.withValues(alpha: .3),
                  child: Text(
                    user.firstName.isEmpty
                        ? '?'
                        : user.firstName[0].toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(user.fullName),
                subtitle: Text(UserRoles.label(user.role)),
                trailing: user.role == UserRoles.administrator
                    ? const Chip(label: Text('Admin'))
                    : PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'password') _resetPassword(user);
                          if (value == 'active') _toggleActive(user);
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: 'password',
                            child: Text('Restablecer contraseña'),
                          ),
                          PopupMenuItem(
                            value: 'active',
                            child: Text(
                              user.isActive
                                  ? 'Desactivar cuenta'
                                  : 'Activar cuenta',
                            ),
                          ),
                        ],
                      ),
                enabled: user.isActive,
              ),
            );
          },
        );
      },
    ),
  );
}
