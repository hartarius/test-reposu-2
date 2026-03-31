import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';

/// Authentication service
/// Supabase Auth wrapper with proper error handling
class AuthService {
  final SupabaseClient _client;

  AuthService(this._client);

  /// Mevcut kullanıcı
  User? get currentUser => _client.auth.currentUser;

  /// Oturum durumu stream'i
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Giriş yapmış mı?
  bool get isAuthenticated => currentUser != null;

  /// Email ile kayıt ol
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: displayName != null ? {'full_name': displayName} : null,
        emailRedirectTo: kIsWeb
            ? _getWebRedirectUrl()
            : 'io.fuarplatform.app://login-callback',
      );

      // Check if user was created
      if (response.user == null) {
        throw AuthException(
            'Kayıt işlemi başarısız oldu. Lütfen tekrar deneyin.');
      }

      return response;
    } on AuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Email ile giriş
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } on AuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Google ile giriş
  Future<bool> signInWithGoogle() async {
    try {
      final redirectUrl = kIsWeb
          ? _getWebRedirectUrl()
          : 'io.fuarplatform.app://login-callback';

      final response = await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: redirectUrl,
        authScreenLaunchMode: kIsWeb
            ? LaunchMode.platformDefault
            : LaunchMode.externalApplication,
      );

      return response;
    } on AuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Apple ile giriş
  Future<bool> signInWithApple() async {
    try {
      final redirectUrl = kIsWeb
          ? _getWebRedirectUrl()
          : 'io.fuarplatform.app://login-callback';

      final response = await _client.auth.signInWithOAuth(
        OAuthProvider.apple,
        redirectTo: redirectUrl,
        authScreenLaunchMode: kIsWeb
            ? LaunchMode.platformDefault
            : LaunchMode.externalApplication,
      );

      return response;
    } on AuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Magic link gönder
  Future<void> sendMagicLink(String email) async {
    try {
      await _client.auth.signInWithOtp(
        email: email,
        emailRedirectTo: kIsWeb
            ? _getWebRedirectUrl()
            : 'io.fuarplatform.app://login-callback',
      );
    } on AuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Şifre sıfırlama emaili gönder
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email,
        redirectTo: kIsWeb
            ? '${_getWebRedirectUrl()}/reset-password'
            : 'io.fuarplatform.app://reset-password',
      );
    } on AuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Şifre güncelle
  Future<UserResponse> updatePassword(String newPassword) async {
    try {
      return await _client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } on AuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Kullanıcı bilgilerini güncelle
  Future<UserResponse> updateUser({
    String? email,
    String? displayName,
  }) async {
    try {
      return await _client.auth.updateUser(
        UserAttributes(
          email: email,
          data: displayName != null ? {'full_name': displayName} : null,
        ),
      );
    } on AuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Çıkış yap
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Oturumu yenile
  Future<AuthResponse> refreshSession() async {
    try {
      return await _client.auth.refreshSession();
    } on AuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Hesabı sil
  Future<void> deleteAccount() async {
    // Not: Bu işlem için backend'de admin API gerekli
    // Şimdilik sadece sign out yapıyoruz
    // Gerçek implementasyonda Edge Function çağrılmalı
    await signOut();
  }

  /// Web redirect URL'i al
  String _getWebRedirectUrl() {
    // Web'de mevcut URL'i kullan
    if (kIsWeb) {
      return Uri.base.origin;
    }
    return 'http://localhost:8080';
  }

  /// Auth hatalarını Türkçe'ye çevir
  Exception _handleAuthError(AuthException e) {
    final message = e.message.toLowerCase();

    if (message.contains('invalid login credentials') ||
        message.contains('invalid_credentials')) {
      return Exception('E-posta veya şifre hatalı');
    }

    if (message.contains('email not confirmed')) {
      return Exception(
          'E-posta adresinizi doğrulamanız gerekiyor. Lütfen gelen kutunuzu kontrol edin.');
    }

    if (message.contains('user already registered') ||
        message.contains('already exists')) {
      return Exception(
          'Bu e-posta adresi zaten kayıtlı. Giriş yapmayı deneyin.');
    }

    if (message.contains('password should be at least') ||
        message.contains('password')) {
      return Exception('Şifre en az 6 karakter olmalı');
    }

    if (message.contains('unable to validate email') ||
        message.contains('invalid email')) {
      return Exception('Geçersiz e-posta adresi');
    }

    if (message.contains('network') || message.contains('connection')) {
      return Exception('İnternet bağlantınızı kontrol edin');
    }

    if (message.contains('rate limit') ||
        message.contains('too many requests')) {
      return Exception(
          'Çok fazla deneme yaptınız. Lütfen birkaç dakika bekleyin.');
    }

    if (message.contains('oauth') || message.contains('provider')) {
      return Exception(
          'Sosyal giriş şu anda kullanılamıyor. E-posta ile giriş yapmayı deneyin.');
    }

    if (message.contains('signup is disabled')) {
      return Exception('Kayıt işlemi şu anda kapalı.');
    }

    // Genel hata
    return Exception('Bir hata oluştu: ${e.message}');
  }
}
