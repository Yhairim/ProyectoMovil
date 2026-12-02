import 'package:flutter/material.dart';

import 'package:proyecto/core/constants/app_colors.dart';
import 'package:proyecto/features/auth/widgets/custom_text_field.dart';
import 'package:proyecto/features/users/models/user_model.dart';
import 'package:proyecto/features/users/services/user_service.dart';

class CreateUserScreen extends StatefulWidget {
  const CreateUserScreen({super.key, required this.administrator});

  final UserModel administrator;

  @override
  State<CreateUserScreen> createState() => _CreateUserScreenState();
}

class _CreateUserScreenState extends State<CreateUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _userService = UserService();
  String _role = UserRoles.authenticatedUser;
  bool _saving = false;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await _userService.createUser(
        requesterRole: widget.administrator.role,
        firstName: _firstName.text,
        lastName: _lastName.text,
        password: _password.text,
        role: _role,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar la cuenta: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Crear usuario')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Text(
            'Nueva cuenta',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Las cuentas solo las crea el administrador.'),
          const SizedBox(height: 22),
          CustomTextField(
            controller: _firstName,
            label: 'Nombre',
            validator: _required,
          ),
          const SizedBox(height: 14),
          CustomTextField(
            controller: _lastName,
            label: 'Apellidos',
            validator: _required,
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _role,
            decoration: const InputDecoration(
              labelText: 'Rol',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
            items: [UserRoles.authenticatedUser, UserRoles.eventAssistant].map((
              role,
            ) {
              return DropdownMenuItem(
                value: role,
                child: Text(UserRoles.label(role)),
              );
            }).toList(),
            onChanged: (value) =>
                setState(() => _role = value ?? UserRoles.authenticatedUser),
          ),
          const SizedBox(height: 14),
          CustomTextField(
            controller: _password,
            label: 'Contraseña (mínimo 8 caracteres)',
            isPassword: true,
            validator: (value) => value == null || value.length < 8
                ? 'Usa al menos 8 caracteres'
                : null,
          ),
          const SizedBox(height: 14),
          CustomTextField(
            controller: _confirm,
            label: 'Confirmar contraseña',
            isPassword: true,
            validator: (value) =>
                value != _password.text ? 'Las contraseñas no coinciden' : null,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _create,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.purple,
              foregroundColor: Colors.white,
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(_saving ? 'Guardando…' : 'Crear cuenta'),
            ),
          ),
        ],
      ),
    ),
  );

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? 'Este campo es obligatorio'
      : null;
}
