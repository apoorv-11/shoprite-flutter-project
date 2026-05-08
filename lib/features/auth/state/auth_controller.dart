import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../data/auth_repository.dart';
import '../data/firebase_auth_data_source.dart';
import '../domain/user_profile.dart';

class AuthState {
  const AuthState({
    required this.user,
    required this.isLoading,
    required this.errorMessage,
  });

  final UserProfile? user;
  final bool isLoading;
  final String? errorMessage;

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    UserProfile? user,
    bool? isLoading,
    String? errorMessage,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final firebaseReady = ref.watch(firebaseReadyProvider);
  final auth = firebaseReady ? FirebaseAuth.instance : FirebaseAuth.instance;
  return AuthRepository(FirebaseAuthDataSource(auth));
});

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref.watch(authRepositoryProvider));
});

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repository)
      : super(const AuthState(user: null, isLoading: false, errorMessage: null)) {
    _subscription = _repository.authState().listen((user) {
      state = state.copyWith(user: user, errorMessage: null);
      _refreshController.add(null);
    });
  }

  final AuthRepository _repository;
  late final StreamSubscription<UserProfile?> _subscription;
  final _refreshController = StreamController<void>.broadcast();

  Stream<void> get refreshStream => _refreshController.stream;

  Future<void> signIn({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await _repository.signIn(email: email, password: password);
      state = state.copyWith(user: user, isLoading: false);
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  Future<void> signUp({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await _repository.signUp(email: email, password: password);
      state = state.copyWith(user: user, isLoading: false);
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  Future<void> signOut() async {
    state = state.copyWith(user: null, isLoading: true, errorMessage: null);
    try {
      await _repository.signOut();
      state = state.copyWith(user: null, isLoading: false);
      _refreshController.add(null);
    } catch (error) {
      // Clear local user even if remote sign-out fails to keep routing consistent.
      state = state.copyWith(user: null, isLoading: false, errorMessage: error.toString());
      _refreshController.add(null);
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    _refreshController.close();
    super.dispose();
  }
}
