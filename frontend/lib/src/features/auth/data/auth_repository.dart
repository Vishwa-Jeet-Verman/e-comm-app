import '../models/app_user.dart';

class AuthSession {
  const AuthSession({required this.user, required this.token});

  final AppUser user;
  final String token;
}

abstract class AuthRepository {
  Future<AuthSession> login({required String identifier, required String password});
  Future<AuthSession> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  });
  Future<AuthSession?> getStoredSession();
  Future<AppUser?> getStoredUser();
  Future<void> logout();
  Future<AppUser> updateProfile(AppUser user);
}