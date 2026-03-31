import SwiftUI

@main
struct FuarPlatformApp: App {
    @StateObject private var appState = AppState()
    
    init() {
        // Initialize Supabase on app launch
        SupabaseManager.shared.initialize()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .task {
                    await appState.checkAuthStatus()
                }
        }
    }
}

// MARK: - App State
@MainActor
final class AppState: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isLoading = true
    @Published var currentUser: Profile?
    
    private let authService = AuthService.shared
    
    func checkAuthStatus() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            if let session = try await authService.getCurrentSession() {
                isAuthenticated = true
                currentUser = try await ProfileRepository.shared.getCurrentProfile()
            } else {
                isAuthenticated = false
                currentUser = nil
            }
        } catch {
            print("Auth check failed: \(error)")
            isAuthenticated = false
        }
    }
    
    func signOut() async {
        do {
            try await authService.signOut()
            isAuthenticated = false
            currentUser = nil
        } catch {
            print("Sign out failed: \(error)")
        }
    }
}
