import 'package:firebase_auth/firebase_auth.dart';

import '../domain/user_profile.dart';
import 'firebase_auth_data_source.dart';

class AuthRepository {
  AuthRepository(this._dataSource);

  final FirebaseAuthDataSource _dataSource;

  Stream<UserProfile?> authState() {
    return _dataSource.authStateChanges().map((user) {
      if (user == null) return null;
      return UserProfile(
        id: user.uid,
        email: user.email ?? '',
        displayName: user.displayName ?? 'ShopRite Member',
      );
    });
  }

  Future<UserProfile> signIn({required String email, required String password}) async {
    final credential = await _dataSource.signIn(email: email, password: password);
    final user = credential.user!;
    return UserProfile(
      id: user.uid,
      email: user.email ?? email,
      displayName: user.displayName ?? 'ShopRite Member',
    );
  }

  Future<UserProfile> signUp({required String email, required String password}) async {
    final credential = await _dataSource.signUp(email: email, password: password);
    final user = credential.user!;
    return UserProfile(
      id: user.uid,
      email: user.email ?? email,
      displayName: user.displayName ?? 'ShopRite Member',
    );
  }

  Future<void> signOut() => _dataSource.signOut();
}

