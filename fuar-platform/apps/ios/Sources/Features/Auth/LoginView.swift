import SwiftUI
import AuthenticationServices

/// Giriş ekranı
struct LoginView: View {
    @StateObject private var viewModel = LoginViewModel()
    @State private var showingSignUp = false
    @State private var showingForgotPassword = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    // Logo & Welcome
                    headerSection
                    
                    // Login form
                    loginForm
                    
                    // Divider
                    divider
                    
                    // Social login
                    socialLoginSection
                    
                    // Sign up link
                    signUpLink
                }
                .padding(24)
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingSignUp) {
                SignUpView()
            }
            .sheet(isPresented: $showingForgotPassword) {
                ForgotPasswordView()
            }
            .alert("Hata", isPresented: $viewModel.showError) {
                Button("Tamam", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }
    
    // MARK: - Header
    
    private var headerSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "globe.europe.africa.fill")
                .font(.system(size: 60))
                .foregroundStyle(.accent)
            
            Text("Fuar Platform")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Dünyanın tüm fuarları, tek bir platformda")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 24)
    }
    
    // MARK: - Login Form
    
    private var loginForm: some View {
        VStack(spacing: 16) {
            // Email
            VStack(alignment: .leading, spacing: 8) {
                Text("E-posta")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                TextField("ornek@email.com", text: $viewModel.email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            
            // Password
            VStack(alignment: .leading, spacing: 8) {
                Text("Şifre")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                SecureField("••••••••", text: $viewModel.password)
                    .textContentType(.password)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            
            // Forgot password
            HStack {
                Spacer()
                Button("Şifremi Unuttum") {
                    showingForgotPassword = true
                }
                .font(.subheadline)
            }
            
            // Login button
            Button {
                Task { await viewModel.signIn() }
            } label: {
                if viewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("Giriş Yap")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.accentColor)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .disabled(viewModel.isLoading || !viewModel.isFormValid)
            
            // Magic link
            Button {
                Task { await viewModel.sendMagicLink() }
            } label: {
                Label("Magic Link ile Giriş", systemImage: "link")
                    .font(.subheadline)
            }
            .disabled(viewModel.email.isEmpty)
        }
    }
    
    // MARK: - Divider
    
    private var divider: some View {
        HStack {
            Rectangle()
                .fill(Color.secondary.opacity(0.3))
                .frame(height: 1)
            
            Text("veya")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            Rectangle()
                .fill(Color.secondary.opacity(0.3))
                .frame(height: 1)
        }
    }
    
    // MARK: - Social Login
    
    private var socialLoginSection: some View {
        VStack(spacing: 12) {
            // Apple Sign In
            SignInWithAppleButton(
                onRequest: { request in
                    request.requestedScopes = [.email, .fullName]
                },
                onCompletion: { result in
                    Task { await viewModel.handleAppleSignIn(result) }
                }
            )
            .signInWithAppleButtonStyle(.black)
            .frame(height: 50)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            
            // Google Sign In
            Button {
                Task { await viewModel.signInWithGoogle() }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "g.circle.fill")
                        .font(.title2)
                    Text("Google ile Giriş")
                        .fontWeight(.medium)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - Sign Up Link
    
    private var signUpLink: some View {
        HStack {
            Text("Hesabınız yok mu?")
                .foregroundStyle(.secondary)
            
            Button("Kayıt Ol") {
                showingSignUp = true
            }
            .fontWeight(.semibold)
        }
        .font(.subheadline)
    }
}

// MARK: - Sign Up View
struct SignUpView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = LoginViewModel()
    @State private var fullName = ""
    @State private var confirmPassword = ""
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Hesap Oluştur")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("Fuarları takip etmeye başlayın")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top)
                    
                    // Form
                    VStack(spacing: 16) {
                        // Full Name
                        TextField("Ad Soyad", text: $fullName)
                            .textContentType(.name)
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        
                        // Email
                        TextField("E-posta", text: $viewModel.email)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        
                        // Password
                        SecureField("Şifre", text: $viewModel.password)
                            .textContentType(.newPassword)
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        
                        // Confirm Password
                        SecureField("Şifre Tekrar", text: $confirmPassword)
                            .textContentType(.newPassword)
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        
                        // Sign Up button
                        Button {
                            Task { await viewModel.signUp(fullName: fullName) }
                        } label: {
                            if viewModel.isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("Kayıt Ol")
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .disabled(viewModel.isLoading || !isFormValid)
                    }
                }
                .padding(24)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                }
            }
            .alert("Hata", isPresented: $viewModel.showError) {
                Button("Tamam", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }
    
    private var isFormValid: Bool {
        !fullName.isEmpty &&
        !viewModel.email.isEmpty &&
        viewModel.password.count >= 6 &&
        viewModel.password == confirmPassword
    }
}

// MARK: - Forgot Password View
struct ForgotPasswordView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = LoginViewModel()
    @State private var emailSent = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                if emailSent {
                    // Success state
                    VStack(spacing: 16) {
                        Image(systemName: "envelope.badge.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.green)
                        
                        Text("E-posta Gönderildi")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Şifre sıfırlama bağlantısı e-posta adresinize gönderildi.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        
                        Button("Tamam") {
                            dismiss()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                } else {
                    // Form
                    VStack(spacing: 16) {
                        Text("Şifremi Unuttum")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("E-posta adresinizi girin, şifre sıfırlama bağlantısı göndereceğiz.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        
                        TextField("E-posta", text: $viewModel.email)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        
                        Button {
                            Task {
                                await viewModel.sendPasswordReset()
                                emailSent = true
                            }
                        } label: {
                            if viewModel.isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("Gönder")
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .disabled(viewModel.isLoading || viewModel.email.isEmpty)
                    }
                }
                
                Spacer()
            }
            .padding(24)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - ViewModel
@MainActor
final class LoginViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var isLoading = false
    @Published var showError = false
    @Published var errorMessage = ""
    
    private let authService = AuthService.shared
    
    var isFormValid: Bool {
        !email.isEmpty && password.count >= 6
    }
    
    func signIn() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await authService.signIn(email: email, password: password)
        } catch {
            showError(error)
        }
    }
    
    func signUp(fullName: String) async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await authService.signUp(email: email, password: password, fullName: fullName)
        } catch {
            showError(error)
        }
    }
    
    func sendMagicLink() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await authService.sendMagicLink(email: email)
        } catch {
            showError(error)
        }
    }
    
    func sendPasswordReset() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await authService.sendPasswordReset(email: email)
        } catch {
            showError(error)
        }
    }
    
    func signInWithGoogle() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await authService.signInWithGoogle()
        } catch {
            showError(error)
        }
    }
    
    func handleAppleSignIn(_ result: Result<ASAuthorization, Error>) async {
        isLoading = true
        defer { isLoading = false }
        
        switch result {
        case .success(let authorization):
            if let credential = authorization.credential as? ASAuthorizationAppleIDCredential {
                do {
                    try await authService.signInWithApple(credential: credential)
                } catch {
                    showError(error)
                }
            }
        case .failure(let error):
            showError(error)
        }
    }
    
    private func showError(_ error: Error) {
        errorMessage = error.localizedDescription
        showError = true
    }
}

#Preview {
    LoginView()
}
