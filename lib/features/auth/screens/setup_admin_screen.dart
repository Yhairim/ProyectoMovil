import 'package:flutter/material.dart';

import 'package:proyecto/features/users/services/user_service.dart';
import 'package:proyecto/features/auth/widgets/custom_text_field.dart';
import 'package:proyecto/features/auth/screens/login_screen.dart';

class SetupAdminScreen extends StatefulWidget {
  const SetupAdminScreen({super.key});

  @override
  State<SetupAdminScreen> createState() => _SetupAdminScreenState();
}

class _SetupAdminScreenState extends State<SetupAdminScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _users = UserService();
  bool _saving = false;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _createAdministrator() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await _users.createInitialAdministrator(
        firstName: _firstName.text,
        lastName: _lastName.text,
        password: _password.text,
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo crear la cuenta: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Configurar CrazyPhoto 360')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            shrinkWrap: true,
            children: [
              const Text(
                'Crear administrador',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Esta cuenta inicial permitirá administrar usuarios y eventos. '
                'Después, solo el administrador podrá crear cuentas.',
              ),
              const SizedBox(height: 24),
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
                validator: (value) => value != _password.text
                    ? 'Las contraseñas no coinciden'
                    : null,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _createAdministrator,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(_saving ? 'Guardando…' : 'Crear administrador'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? 'Este campo es obligatorio'
      : null;
}
