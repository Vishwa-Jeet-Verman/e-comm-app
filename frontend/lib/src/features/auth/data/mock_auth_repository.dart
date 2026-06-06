import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/providers.dart';
import '../../../core/services/token_storage_service.dart';
import '../models/app_user.dart';
import 'auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return MockAuthRepository(ref.read(tokenStorageServiceProvider));
});

class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._tokenStorageService);

  final TokenStorageService _tokenStorageService;

  @override
  Future<AuthSession> login({required String identifier, required String password}) async {
    final response = await http.post(
      Uri.parse('$kApiBaseUrl/auth/login'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'identifier': identifier.trim(), 'password': password.trim()}),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = _errorMessage(response.body) ?? 'Invalid credentials. Use demo accounts or register a new one.';
      throw AuthException(message);
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    final token = payload['token'] as String?;
    final userJson = payload['user'] as Map<String, dynamic>?;
    if (token == null || userJson == null) {
      throw const AuthException('Invalid login response from backend.');
    }

    final user = _userFromJson(userJson);
    await _tokenStorageService.saveToken(token);
    return AuthSession(user: user, token: token);
  }

  @override
  Future<AuthSession> register({required String name, required String email, required String phone, required String password}) async {
    final response = await http.post(
      Uri.parse('$kApiBaseUrl/auth/register'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'password': password.trim(),
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = _errorMessage(response.body) ?? 'Unable to register account.';
      throw AuthException(message);
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    final token = payload['token'] as String?;
    final userJson = payload['user'] as Map<String, dynamic>?;
    if (token == null || userJson == null) {
      throw const AuthException('Invalid registration response from backend.');
    }

    final user = _userFromJson(userJson, fallbackName: name.trim(), fallbackEmail: email.trim(), fallbackPhone: phone.trim());
    await _tokenStorageService.saveToken(token);
    return AuthSession(user: user, token: token);
  }

  @override
  Future<AppUser?> getStoredUser() async {
    final session = await getStoredSession();
    return session?.user;
  }

  @override
  Future<AuthSession?> getStoredSession() async {
    final token = await _tokenStorageService.readToken();
    if (token == null) {
      return null;
    }

    final response = await http.get(
      Uri.parse('$kApiBaseUrl/auth/verify'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      return null;
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    final userJson = payload['user'] as Map<String, dynamic>?;
    if (userJson == null) {
      return null;
    }
    return AuthSession(user: _userFromJson(userJson), token: token);
  }

  @override
  Future<void> logout() async {
    final token = await _tokenStorageService.readToken();
    if (token != null) {
      await http.post(
        Uri.parse('$kApiBaseUrl/auth/logout'),
        headers: {'Authorization': 'Bearer $token'},
      );
    }
    await _tokenStorageService.clearToken();
  }

  @override
  Future<AppUser> updateProfile(AppUser user) async {
    final token = await _tokenStorageService.readToken();
    if (token == null) {
      throw const AuthException('You must be signed in to update the profile.');
    }

    final parts = user.name.trim().split(RegExp(r'\s+'));
    final firstName = parts.isEmpty ? user.name.trim() : parts.first;
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    final response = await http.put(
      Uri.parse('$kApiBaseUrl/user/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'firstName': firstName,
        'lastName': lastName,
        'phone': user.phone,
        'city': user.city,
        'avatar': user.avatarUrl,
        'bio': user.bio,
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = _errorMessage(response.body) ?? 'Failed to update profile.';
      throw AuthException(message);
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    return _userFromJson(payload, fallbackName: user.name, fallbackEmail: user.email, fallbackPhone: user.phone);
  }
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

AppUser _userFromJson(
  Map<String, dynamic> json, {
  String? fallbackName,
  String? fallbackEmail,
  String? fallbackPhone,
}) {
  final firstName = (json['firstName'] as String? ?? '').trim();
  final lastName = (json['lastName'] as String? ?? '').trim();
  final name = (json['name'] as String? ?? '$firstName $lastName').trim();
  final email = (json['email'] as String? ?? fallbackEmail ?? '').trim();
  final phone = (json['phone'] as String? ?? fallbackPhone ?? '').trim();
  final roleText = (json['role'] as String? ?? 'buyer').toLowerCase();
  final role = switch (roleText) {
    'admin' => UserRole.admin,
    'seller' => UserRole.seller,
    _ => UserRole.buyer,
  };
  return AppUser(
    id: (json['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString()),
    name: name.isNotEmpty ? name : (fallbackName ?? 'User'),
    email: email,
    phone: phone,
    role: role,
    city: (json['city'] as String? ?? 'Not set').trim(),
    avatarUrl: (json['avatar'] as String? ?? json['avatarUrl'] as String? ?? 'https://i.pravatar.cc/300?u=$email').trim(),
    bio: (json['bio'] as String? ?? '').trim(),
  );
}

String? _errorMessage(String body) {
  try {
    final payload = jsonDecode(body);
    if (payload is Map<String, dynamic>) {
      final message = payload['error'] as String?;
      if (message != null && message.trim().isNotEmpty) {
        return message;
      }
      final details = payload['details'] as String?;
      if (details != null && details.trim().isNotEmpty) {
        return details;
      }
    }
  } catch (_) {
    // Fall through to null.
  }
  return null;
}