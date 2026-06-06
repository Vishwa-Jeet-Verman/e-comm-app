import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../data/mock_auth_repository.dart';
import '../models/app_user.dart';

class AuthState {
  const AuthState({
    required this.isLoading,
    required this.user,
    required this.token,
    this.errorMessage,
  });

  const AuthState.unauthenticated() : this(isLoading: false, user: null, token: null);

  final bool isLoading;
  final AppUser? user;
  final String? token;
  final String? errorMessage;

  bool get isAuthenticated => user != null && token != null;

  AuthState copyWith({
    bool? isLoading,
    AppUser? user,
    String? token,
    String? errorMessage,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      token: token ?? this.token,
      errorMessage: errorMessage,
    );
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);

class AuthController extends Notifier<AuthState> {
  late final AuthRepository _repository = ref.read(authRepositoryProvider);

  @override
  AuthState build() {
    unawaited(_restoreSession());
    return const AuthState.unauthenticated();
  }

  Future<void> login({required String identifier, required String password}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final session = await _repository.login(identifier: identifier.trim(), password: password.trim());
      state = state.copyWith(isLoading: false, user: session.user, token: session.token);
    } on AuthException catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.message);
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final session = await _repository.register(
        name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
        password: password.trim(),
      );
      state = state.copyWith(isLoading: false, user: session.user, token: session.token);
    } on AuthException catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.message);
    }
  }

  Future<void> updateProfile(AppUser user) async {
    final updated = await _repository.updateProfile(user);
    state = state.copyWith(user: updated);
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState.unauthenticated();
  }

  Future<void> _restoreSession() async {
    final session = await _repository.getStoredSession();
    if (session == null) {
      return;
    }
    state = state.copyWith(user: session.user, token: session.token);
  }
}