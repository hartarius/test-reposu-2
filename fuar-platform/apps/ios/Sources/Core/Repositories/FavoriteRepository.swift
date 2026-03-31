import Foundation
import Supabase

/// Favoriler için repository
final class FavoriteRepository: Sendable {
    static let shared = FavoriteRepository()
    
    private var client: SupabaseClient {
        SupabaseManager.shared.client
    }
    
    private init() {}
    
    // MARK: - Fetch Methods
    
    /// Kullanıcının tüm favorilerini getir
    func getFavorites() async throws -> [Favorite] {
        guard let userId = try await client.auth.session.user.id else {
            throw FavoriteError.notAuthenticated
        }
        
        let response: [Favorite] = try await client.from("favorites")
            .select("*, fairs(*)")
            .eq("user_id", value: userId.uuidString)
            .order("created_at", ascending: false)
            .execute()
            .value
        
        return response
    }
    
    /// Bir fuarın favorilerde olup olmadığını kontrol et
    func isFavorite(fairId: UUID) async throws -> Bool {
        guard let userId = try await client.auth.session.user.id else {
            return false
        }
        
        let response: [Favorite] = try await client.from("favorites")
            .select("id")
            .eq("user_id", value: userId.uuidString)
            .eq("fair_id", value: fairId.uuidString)
            .limit(1)
            .execute()
            .value
        
        return !response.isEmpty
    }
    
    /// Favori ID'sini getir (varsa)
    func getFavoriteId(fairId: UUID) async throws -> UUID? {
        guard let userId = try await client.auth.session.user.id else {
            return nil
        }
        
        let response: [Favorite] = try await client.from("favorites")
            .select("id")
            .eq("user_id", value: userId.uuidString)
            .eq("fair_id", value: fairId.uuidString)
            .limit(1)
            .execute()
            .value
        
        return response.first?.id
    }
    
    // MARK: - Mutation Methods
    
    /// Favorilere ekle
    @discardableResult
    func addFavorite(fairId: UUID, notes: String? = nil) async throws -> Favorite {
        guard let userId = try await client.auth.session.user.id else {
            throw FavoriteError.notAuthenticated
        }
        
        let newFavorite = [
            "user_id": userId.uuidString,
            "fair_id": fairId.uuidString,
            "notes": notes ?? ""
        ]
        
        let response: Favorite = try await client.from("favorites")
            .insert(newFavorite)
            .select("*, fairs(*)")
            .single()
            .execute()
            .value
        
        return response
    }
    
    /// Favorilerden kaldır
    func removeFavorite(fairId: UUID) async throws {
        guard let userId = try await client.auth.session.user.id else {
            throw FavoriteError.notAuthenticated
        }
        
        try await client.from("favorites")
            .delete()
            .eq("user_id", value: userId.uuidString)
            .eq("fair_id", value: fairId.uuidString)
            .execute()
    }
    
    /// Favori ID ile sil
    func removeFavorite(id: UUID) async throws {
        try await client.from("favorites")
            .delete()
            .eq("id", value: id.uuidString)
            .execute()
    }
    
    /// Favori toggle (ekle/çıkar)
    func toggleFavorite(fairId: UUID) async throws -> Bool {
        let isFav = try await isFavorite(fairId: fairId)
        
        if isFav {
            try await removeFavorite(fairId: fairId)
            return false
        } else {
            try await addFavorite(fairId: fairId)
            return true
        }
    }
    
    /// Favori notunu güncelle
    func updateNotes(favoriteId: UUID, notes: String) async throws {
        try await client.from("favorites")
            .update(["notes": notes])
            .eq("id", value: favoriteId.uuidString)
            .execute()
    }
}

// MARK: - Errors
enum FavoriteError: Error, LocalizedError {
    case notAuthenticated
    case alreadyFavorited
    case notFound
    
    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "Favorilere eklemek için giriş yapmalısınız"
        case .alreadyFavorited:
            return "Bu fuar zaten favorilerinizde"
        case .notFound:
            return "Favori bulunamadı"
        }
    }
}
