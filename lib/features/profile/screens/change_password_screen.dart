import 'package:flutter/material.dart';

import 'package:proyecto/features/auth/widgets/custom_text_field.dart';
import 'package:proyecto/features/users/models/user_model.dart';
import 'package:proyecto/features/users/services/user_service.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  final _users = UserService();
  bool _saving = false;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || widget.user.id == null) return;
    setState(() => _saving = true);
    try {
      await _users.changePassword(
        userId: widget.user.id!,
        currentPassword: _current.text,
        newPassword: _next.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Contraseña actualizada.')));
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No se pudo actualizar: $error')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cambiar contraseña')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          CustomTextField(
            controller: _current,
            label: 'Contraseña actual',
            isPassword: true,
            validator: _required,
          ),
          const SizedBox(height: 14),
          CustomTextField(
            controller: _next,
            label: 'Nueva contraseña (mínimo 8 caracteres)',
            isPassword: true,
            validator: (value) => value == null || value.length < 8
                ? 'Usa al menos 8 caracteres'
                : null,
          ),
          const SizedBox(height: 14),
          CustomTextField(
            controller: _confirm,
            label: 'Confirmar nueva contraseña',
            isPassword: true,
            validator: (value) =>
                value != _next.text ? 'Las contraseñas no coinciden' : null,
          ),
          const SizedBox(height: 22),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(_saving ? 'Guardando…' : 'Actualizar contraseña'),
            ),
          ),
        ],
      ),
    ),
  );

  String? _required(String? value) =>
      value == null || value.isEmpty ? 'Ingresa tu contraseña actual' : null;
}
