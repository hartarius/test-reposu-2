import Foundation
import Supabase

/// Kullanıcı profili için repository
final class ProfileRepository: Sendable {
    static let shared = ProfileRepository()
    
    private var client: SupabaseClient {
        SupabaseManager.shared.client
    }
    
    private init() {}
    
    // MARK: - Fetch Methods
    
    /// Mevcut kullanıcının profilini getir
    func getCurrentProfile() async throws -> Profile? {
        guard let userId = try await client.auth.session.user.id else {
            return nil
        }
        
        return try await getProfile(userId: userId)
    }
    
    /// ID ile profil getir
    func getProfile(userId: UUID) async throws -> Profile? {
        let response: [Profile] = try await client.from("profiles")
            .select()
            .eq("id", value: userId.uuidString)
            .limit(1)
            .execute()
            .value
        
        return response.first
    }
    
    // MARK: - Update Methods
    
    /// Profili güncelle
    func updateProfile(_ profile: Profile) async throws -> Profile {
        let response: Profile = try await client.from("profiles")
            .update(profile)
            .eq("id", value: profile.id.uuidString)
            .select()
            .single()
            .execute()
            .value
        
        return response
    }
    
    /// Tercih edilen kategorileri güncelle
    func updatePreferredCategories(_ categories: [String]) async throws {
        guard let userId = try await client.auth.session.user.id else {
            throw ProfileError.notAuthenticated
        }
        
        try await client.from("profiles")
            .update(["preferred_categories": categories])
            .eq("id", value: userId.uuidString)
            .execute()
    }
    
    /// Tercih edilen ülkeleri güncelle
    func updatePreferredCountries(_ countries: [String]) async throws {
        guard let userId = try await client.auth.session.user.id else {
            throw ProfileError.notAuthenticated
        }
        
        try await client.from("profiles")
            .update(["preferred_countries": countries])
            .eq("id", value: userId.uuidString)
            .execute()
    }
    
    /// Bildirim ayarlarını güncelle
    func updateNotificationSettings(enabled: Bool, daysBefore: Int) async throws {
        guard let userId = try await client.auth.session.user.id else {
            throw ProfileError.notAuthenticated
        }
        
        try await client.from("profiles")
            .update([
                "notifications_enabled": enabled,
                "reminder_days_before": daysBefore
            ])
            .eq("id", value: userId.uuidString)
            .execute()
    }
}

// MARK: - Errors
enum ProfileError: Error, LocalizedError {
    case notAuthenticated
    case profileNotFound
    case updateFailed
    
    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "Kullanıcı oturumu bulunamadı"
        case .profileNotFound:
            return "Profil bulunamadı"
        case .updateFailed:
            return "Profil güncellenemedi"
        }
    }
}
