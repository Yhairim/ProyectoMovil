import 'package:flutter/material.dart';

import 'package:proyecto/features/users/services/user_service.dart';
import 'package:proyecto/features/auth/screens/login_screen.dart';
import 'package:proyecto/features/auth/screens/setup_admin_screen.dart';

class AuthCheckScreen extends StatefulWidget {
  const AuthCheckScreen({super.key});

  @override
  State<AuthCheckScreen> createState() => _AuthCheckScreenState();
}

class _AuthCheckScreenState extends State<AuthCheckScreen> {
  @override
  void initState() {
    super.initState();
    _routeToInitialScreen();
  }

  Future<void> _routeToInitialScreen() async {
    final userService = UserService();
    final hasAdministrator = await userService.hasAdministrator();
    if (!mounted) return;

    final Widget screen = hasAdministrator
        ? const LoginScreen()
        : const SetupAdminScreen();
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
