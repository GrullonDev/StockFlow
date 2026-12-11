import 'package:firebase_auth/firebase_auth.dart' as fb;

abstract interface class AuthRepository {
  Stream<fb.User?> get authStateChanges;
  fb.User? get currentUser;
  Future<fb.UserCredential> signIn(String email, String password);
  Future<fb.UserCredential> register(String email, String password);
  Future<void> sendPasswordReset(String email);
  Future<void> signOut();
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);
  final fb.FirebaseAuth _auth;

  @override
  Stream<fb.User?> get authStateChanges => _auth.authStateChanges();

  @override
  fb.User? get currentUser => _auth.currentUser;

  @override
  Future<fb.UserCredential> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  @override
  Future<fb.UserCredential> register(String email, String password) =>
      _auth.createUserWithEmailAndPassword(email: email, password: password);

  @override
  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  @override
  Future<void> signOut() => _auth.signOut();
}
