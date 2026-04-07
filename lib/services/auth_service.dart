import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final supabase = Supabase.instance.client;
  
Future<void> signUp(
  String email,
  String password,
  String firstName,
  String lastName,
) async {
  final res = await supabase.auth.signUp(
    email: email,
    password: password,
    emailRedirectTo: 'io.supabase.flutter://login-callback/',
  );

  final user = res.user;

  if (user != null) {
    await supabase.from('users').insert({
      'id': user.id,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
    });
  }
}

  Future<void> signIn(String email, String password) async {
    await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signInWithGoogle() async {
    await supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'io.supabase.flutter://login-callback/',
    );
  }

  Future<void> logout() async {
    await supabase.auth.signOut();
  }

  User? get currentUser => supabase.auth.currentUser;
}