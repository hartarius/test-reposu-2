import Foundation
import Supabase
import AuthenticationServices

/// Authentication servisi
@MainActor
final class AuthService: ObservableObject {
    static let shared = AuthService()
    
    private var client: SupabaseClient {
        SupabaseManager.shared.client
    }
    
    @Published var currentSession: Session?
    @Published var isLoading = false
    @Published var error: AuthError?
    
    private init() {
        // Auth state değişikliklerini dinle
        Task {
            for await state in client.auth.authStateChanges {
                await MainActor.run {
                    self.currentSession = state.session
                }
            }
        }
    }
    
    // MARK: - Session
    
    /// Mevcut session'ı getir
    func getCurrentSession() async throws -> Session? {
        return try await client.auth.session
    }
    
    /// Kullanıcı oturum açmış mı?
    var isAuthenticated: Bool {
        currentSession != nil
    }
    
    // MARK: - Email Auth
    
    /// Email/Password ile kayıt
    func signUp(email: String, password: String, fullName: String?) async throws {
        isLoading = true
        defer { isLoading = false }
        
        var metadata: [String: AnyJSON] = [:]
        if let fullName = fullName {
            metadata["full_name"] = .string(fullName)
        }
        
        _ = try await client.auth.signUp(
            email: email,
            password: password,
            data: metadata
        )
    }
    
    /// Email/Password ile giriş
    func signIn(email: String, password: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        _ = try await client.auth.signIn(
            email: email,
            password: password
        )
    }
    
    /// Magic link gönder
    func sendMagicLink(email: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        try await client.auth.signInWithOTP(
            email: email,
            redirectTo: URL(string: "fuarplatform://auth-callback")
        )
    }
    
    /// Şifre sıfırlama emaili gönder
    func sendPasswordReset(email: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        try await client.auth.resetPasswordForEmail(
            email,
            redirectTo: URL(string: "fuarplatform://reset-password")
        )
    }
    
    // MARK: - OAuth
    
    /// Google ile giriş
    func signInWithGoogle() async throws {
        isLoading = true
        defer { isLoading = false }
        
        try await client.auth.signInWithOAuth(
            provider: .google,
            redirectTo: URL(string: "fuarplatform://auth-callback")
        )
    }
    
    /// Apple ile giriş
    func signInWithApple(credential: ASAuthorizationAppleIDCredential) async throws {
        isLoading = true
        defer { isLoading = false }
        
        guard let identityToken = credential.identityToken,
              let tokenString = String(data: identityToken, encoding: .utf8) else {
            throw AuthError.invalidCredential
        }
        
        _ = try await client.auth.signInWithIdToken(
            credentials: .init(
                provider: .apple,
                idToken: tokenString
            )
        )
    }
    
    // MARK: - Sign Out
    
    /// Çıkış yap
    func signOut() async throws {
        try await client.auth.signOut()
        currentSession = nil
    }
    
    // MARK: - User Management
    
    /// Kullanıcı bilgilerini güncelle
    func updateUser(email: String? = nil, password: String? = nil, data: [String: AnyJSON]? = nil) async throws {
        var attributes = UserAttributes()
        
        if let email = email {
            attributes.email = email
        }
        if let password = password {
            attributes.password = password
        }
        if let data = data {
            attributes.data = data
        }
        
        _ = try await client.auth.update(user: attributes)
    }
    
    /// Hesabı sil
    func deleteAccount() async throws {
        // Bu işlem için Edge Function gerekli (admin yetkisi)
        // TODO: Implement via Edge Function
        throw AuthError.notSupported
    }
}

// MARK: - Errors
enum AuthError: Error, LocalizedError {
    case invalidCredential
    case notSupported
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidCredential:
            return "Geçersiz kimlik bilgileri"
        case .notSupported:
            return "Bu işlem desteklenmiyor"
        case .unknown(let message):
            return message
        }
    }
}
