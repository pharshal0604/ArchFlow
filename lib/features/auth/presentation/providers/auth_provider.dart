import 'package:archflow/features/auth/data/models/user_model.dart';
import 'package:archflow/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;
  final bool isProfileComplete;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.isAuthenticated = false,
    this.isProfileComplete = false,
  });

  AuthState copyWith({
    Object? user = _undefined,
    bool? isLoading,
    Object? error = _undefined,
    bool? isAuthenticated,
    bool? isProfileComplete,
  }) {
    return AuthState(
      user: user == _undefined ? this.user : user as UserModel?,
      isLoading: isLoading ?? this.isLoading,
      error: error == _undefined ? this.error : error as String?,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
    );
  }
}

const _undefined = Object();

class AuthNotifier extends Notifier<AuthState> {
  final _storage = const FlutterSecureStorage();

  @override
  AuthState build() {
    Future.microtask(() => _checkAuthStatus());
    return const AuthState();
  }

  AuthRepository get _authRepository => ref.read(authRepositoryProvider);

  Future<void> _checkAuthStatus() async {
    state = state.copyWith(isLoading: true);

    try {
      final user = await _authRepository.getCurrentUser();
      final profileDone =
          await _storage.read(key: 'profile_complete') == 'true';

      if (user != null) {
        state = state.copyWith(
          user: user,
          isAuthenticated: true,
          isProfileComplete: profileDone,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required bool agreedToTerms,
    String role = 'STUDENT',
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _authRepository.register(
        name: name,
        email: email,
        password: password,
        agreedToTerms: agreedToTerms,
        role: role,
      );

      state = state.copyWith(
        user: response.user,
        isAuthenticated: true,
        isProfileComplete: false,
        isLoading: false,
        error: null,
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _authRepository.login(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );

      final profileDone =
          await _storage.read(key: 'profile_complete') == 'true';

      state = state.copyWith(
        user: response.user,
        isAuthenticated: true,
        isProfileComplete: profileDone,
        isLoading: false,
        error: null,
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return false;
    }
  }

  Future<void> setProfileComplete() async {
    await _storage.write(key: 'profile_complete', value: 'true');
    state = state.copyWith(isProfileComplete: true);
  }

  Future<bool> refreshToken() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _authRepository.refreshToken();

      state = state.copyWith(
        user: response.user,
        isAuthenticated: true,
        isLoading: false,
        error: null,
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _authRepository.logout();
    } finally {
      await _storage.delete(key: 'profile_complete');
      state = const AuthState();
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
