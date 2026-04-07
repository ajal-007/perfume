import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool isLoading = false;

Future<bool> login(String email, String password) async {
  try {
    isLoading = true;
    notifyListeners();

    await _authService.signIn(email, password); // ✅ actual call

    return true;
  } catch (e) {
    debugPrint("Login error: $e");
    return false;
  } finally {
    isLoading = false;
    notifyListeners();
  }
}
Future<void> signup(
  String email,
  String password,
  String firstName,
  String lastName,
) async {
  try {
    isLoading = true;
    notifyListeners();

    await _authService.signUp(
      email,
      password,
      firstName,
      lastName,
    );
  } catch (e) {
    debugPrint(e.toString());
  } finally {
    isLoading = false;
    notifyListeners();
  }
}

  Future<void> googleLogin() async {
    await _authService.signInWithGoogle();
  }

  Future<void> logout() async {
    await _authService.logout();
  }
}