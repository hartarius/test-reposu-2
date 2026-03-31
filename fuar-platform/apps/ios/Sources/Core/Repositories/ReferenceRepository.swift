import Foundation
import Supabase

/// Kategoriler ve ülkeler için repository
final class ReferenceRepository: Sendable {
    static let shared = ReferenceRepository()
    
    private var client: SupabaseClient {
        SupabaseManager.shared.client
    }
    
    // Cache
    private var cachedCategories: [Category]?
    private var cachedCountries: [Country]?
    
    private init() {}
    
    // MARK: - Categories
    
    /// Tüm kategorileri getir
    func getCategories(forceRefresh: Bool = false) async throws -> [Category] {
        if !forceRefresh, let cached = cachedCategories {
            return cached
        }
        
        let response: [Category] = try await client.from("categories")
            .select()
            .order("fair_count", ascending: false)
            .execute()
            .value
        
        cachedCategories = response
        return response
    }
    
    /// Popüler kategorileri getir
    func getPopularCategories(limit: Int = 10) async throws -> [Category] {
        let response: [Category] = try await client.from("categories")
            .select()
            .order("fair_count", ascending: false)
            .limit(limit)
            .execute()
            .value
        
        return response
    }
    
    /// ID ile kategori getir
    func getCategory(id: UUID) async throws -> Category? {
        let response: [Category] = try await client.from("categories")
            .select()
            .eq("id", value: id.uuidString)
            .limit(1)
            .execute()
            .value
        
        return response.first
    }
    
    // MARK: - Countries
    
    /// Tüm ülkeleri getir
    func getCountries(forceRefresh: Bool = false) async throws -> [Country] {
        if !forceRefresh, let cached = cachedCountries {
            return cached
        }
        
        let response: [Country] = try await client.from("countries")
            .select()
            .order("fair_count", ascending: false)
            .execute()
            .value
        
        cachedCountries = response
        return response
    }
    
    /// Popüler ülkeleri getir
    func getPopularCountries(limit: Int = 10) async throws -> [Country] {
        let response: [Country] = try await client.from("countries")
            .select()
            .order("fair_count", ascending: false)
            .limit(limit)
            .execute()
            .value
        
        return response
    }
    
    /// Kıtaya göre ülkeleri getir
    func getCountries(continent: String) async throws -> [Country] {
        let response: [Country] = try await client.from("countries")
            .select()
            .eq("continent", value: continent)
            .order("name", ascending: true)
            .execute()
            .value
        
        return response
    }
    
    /// Kod ile ülke getir
    func getCountry(code: String) async throws -> Country? {
        let response: [Country] = try await client.from("countries")
            .select()
            .eq("code", value: code.uppercased())
            .limit(1)
            .execute()
            .value
        
        return response.first
    }
    
    // MARK: - Cache Management
    
    /// Cache'i temizle
    func clearCache() {
        cachedCategories = nil
        cachedCountries = nil
    }
}
