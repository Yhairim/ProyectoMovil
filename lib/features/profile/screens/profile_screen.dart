import 'package:flutter/material.dart';

import 'package:proyecto/core/constants/app_colors.dart';
import 'package:proyecto/features/auth/screens/login_screen.dart';
import 'package:proyecto/features/users/models/user_model.dart';
import 'package:proyecto/features/users/screens/user_management_screen.dart';
import 'package:proyecto/features/profile/screens/change_password_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.user});

  final UserModel user;

  void _logout(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(22),
    children: [
      const Text(
        'Mi cuenta',
        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 22),
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.cyan, AppColors.purple],
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 36,
              backgroundColor: Colors.white54,
              child: Icon(Icons.person, color: AppColors.navy, size: 38),
            ),
            const SizedBox(height: 12),
            Text(
              user.fullName.isEmpty ? 'Usuario CrazyPhoto' : user.fullName,
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      _ProfileTile(
        icon: Icons.badge_outlined,
        title: 'Tipo de cuenta',
        value: UserRoles.label(user.role),
      ),
      const _ProfileTile(
        icon: Icons.camera_alt_outlined,
        title: 'Aplicación',
        value: 'CrazyPhoto 360',
      ),
      if (user.role == UserRoles.administrator) ...[
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0x335CE1E6),
              child: Icon(Icons.groups_outlined, color: AppColors.purple),
            ),
            title: const Text('Administrar usuarios'),
            subtitle: const Text('Crear cuentas y restablecer contraseñas'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => UserManagementScreen(administrator: user),
              ),
            ),
          ),
        ),
      ],
      const SizedBox(height: 12),
      Card(
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0x33CB6CE6),
            child: Icon(Icons.lock_reset_outlined, color: AppColors.purple),
          ),
          title: const Text('Cambiar contraseña'),
          subtitle: const Text('Actualiza tu contraseña de acceso'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChangePasswordScreen(user: user),
            ),
          ),
        ),
      ),
      const SizedBox(height: 20),
      OutlinedButton.icon(
        onPressed: () => _logout(context),
        icon: const Icon(Icons.logout),
        label: const Text('Cerrar sesión'),
      ),
      const SizedBox(height: 18),
      Text(
        'CrazyPhoto 360',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.blueGrey.shade400),
      ),
    ],
  );
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(vertical: 5),
    leading: CircleAvatar(
      backgroundColor: AppColors.cyan.withValues(alpha: .2),
      child: Icon(icon, color: AppColors.purple),
    ),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Text(value),
  );
}
