import 'package:proyecto/features/users/models/user_model.dart';
import 'package:proyecto/features/users/services/user_service.dart';

class AuthService {
  AuthService({UserService? userService})
    : _userService = userService ?? UserService();

  final UserService _userService;

  Future<UserModel?> login(String fullName, String password) =>
      _userService.authenticateLocal(fullName, password);
}
