import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/services.dart';
import 'core_providers.dart';

/// Auth state notifier
class AuthNotifier extends Notifier<AuthState?> {
  late AuthService _authService;
  
  @override
  AuthState? build() {
    _authService = ref.watch(authServiceProvider);
    
    // Auth state değişikliklerini dinle
    _authService.authStateChanges.listen((state) {
      this.state = state;
    });
    
    return null;
  }
  
  User? get currentUser => _authService.currentUser;
  bool get isAuthenticated => _authService.isAuthenticated;
  
  Future<void> signInWithEmail(String email, String password) async {
    await _authService.signInWithEmail(email: email, password: password);
  }
  
  Future<void> signUp(String email, String password, {String? displayName}) async {
    await _authService.signUp(
      email: email,
      password: password,
      displayName: displayName,
    );
  }
  
  Future<void> signInWithGoogle() async {
    await _authService.signInWithGoogle();
  }
  
  Future<void> signInWithApple() async {
    await _authService.signInWithApple();
  }
  
  Future<void> sendMagicLink(String email) async {
    await _authService.sendMagicLink(email);
  }
  
  Future<void> sendPasswordResetEmail(String email) async {
    await _authService.sendPasswordResetEmail(email);
  }
  
  Future<void> signOut() async {
    await _authService.signOut();
  }
}

/// Auth state provider
final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState?>(() {
  return AuthNotifier();
});

/// Mevcut kullanıcı provider
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authNotifierProvider);
  return authState?.session?.user;
});

/// Oturum açık mı provider
final isAuthenticatedProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user != null;
});
