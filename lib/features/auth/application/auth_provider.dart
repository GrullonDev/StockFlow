import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_system/core/providers.dart';

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final authActionsProvider = Provider<AuthActions>((ref) {
  return AuthActions(ref);
});

class AuthActions {
  AuthActions(this._ref);
  final Ref _ref;

  Future<void> signIn(String email, String password) =>
      _ref.read(authRepositoryProvider).signIn(email, password);

  Future<void> register(String email, String password) =>
      _ref.read(authRepositoryProvider).register(email, password);

  Future<void> sendPasswordReset(String email) =>
      _ref.read(authRepositoryProvider).sendPasswordReset(email);

  Future<void> signOut() => _ref.read(authRepositoryProvider).signOut();
}
