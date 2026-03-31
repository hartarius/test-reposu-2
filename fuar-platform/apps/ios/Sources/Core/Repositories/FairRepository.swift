import Foundation
import Supabase

/// Fuar verileri için repository
final class FairRepository: Sendable {
    static let shared = FairRepository()
    
    private var client: SupabaseClient {
        SupabaseManager.shared.client
    }
    
    private init() {}
    
    // MARK: - Fetch Methods
    
    /// Tüm fuarları getir (pagination ile)
    func getFairs(
        page: Int = 1,
        limit: Int = 20,
        categories: [String]? = nil,
        countries: [String]? = nil,
        searchQuery: String? = nil,
        upcoming: Bool = true
    ) async throws -> [Fair] {
        var query = client.from("fairs")
            .select()
        
        // Filters
        if upcoming {
            let now = ISO8601DateFormatter().string(from: Date())
            query = query.gte("start_date", value: now)
        }
        
        if let categories = categories, !categories.isEmpty {
            query = query.overlaps("categories", value: categories)
        }
        
        if let countries = countries, !countries.isEmpty {
            query = query.in("country_code", values: countries)
        }
        
        if let searchQuery = searchQuery, !searchQuery.isEmpty {
            query = query.textSearch("name", query: searchQuery, config: "turkish")
        }
        
        // Pagination & Ordering
        let offset = (page - 1) * limit
        query = query
            .order("start_date", ascending: true)
            .range(from: offset, to: offset + limit - 1)
        
        let response: [Fair] = try await query.execute().value
        return response
    }
    
    /// Tek bir fuar getir
    func getFair(id: UUID) async throws -> Fair? {
        let response: [Fair] = try await client.from("fairs")
            .select()
            .eq("id", value: id.uuidString)
            .limit(1)
            .execute()
            .value
        
        return response.first
    }
    
    /// Slug ile fuar getir
    func getFair(slug: String) async throws -> Fair? {
        let response: [Fair] = try await client.from("fairs")
            .select()
            .eq("slug", value: slug)
            .limit(1)
            .execute()
            .value
        
        return response.first
    }
    
    /// Kategoriye göre fuarlar
    func getFairsByCategory(_ category: String, limit: Int = 10) async throws -> [Fair] {
        let now = ISO8601DateFormatter().string(from: Date())
        
        let response: [Fair] = try await client.from("fairs")
            .select()
            .contains("categories", value: [category])
            .gte("start_date", value: now)
            .order("start_date", ascending: true)
            .limit(limit)
            .execute()
            .value
        
        return response
    }
    
    /// Ülkeye göre fuarlar
    func getFairsByCountry(_ countryCode: String, limit: Int = 10) async throws -> [Fair] {
        let now = ISO8601DateFormatter().string(from: Date())
        
        let response: [Fair] = try await client.from("fairs")
            .select()
            .eq("country_code", value: countryCode)
            .gte("start_date", value: now)
            .order("start_date", ascending: true)
            .limit(limit)
            .execute()
            .value
        
        return response
    }
    
    /// Yaklaşan fuarlar (7 gün içinde)
    func getUpcomingFairs(days: Int = 7, limit: Int = 10) async throws -> [Fair] {
        let now = Date()
        let endDate = Calendar.current.date(byAdding: .day, value: days, to: now)!
        
        let nowStr = ISO8601DateFormatter().string(from: now)
        let endStr = ISO8601DateFormatter().string(from: endDate)
        
        let response: [Fair] = try await client.from("fairs")
            .select()
            .gte("start_date", value: nowStr)
            .lte("start_date", value: endStr)
            .order("start_date", ascending: true)
            .limit(limit)
            .execute()
            .value
        
        return response
    }
    
    /// Popüler fuarlar (en çok favorilenmiş)
    func getPopularFairs(limit: Int = 10) async throws -> [Fair] {
        // Bu sorgu için RPC function kullanılabilir
        // Şimdilik verified fuarları döndürüyoruz
        let now = ISO8601DateFormatter().string(from: Date())
        
        let response: [Fair] = try await client.from("fairs")
            .select()
            .eq("is_verified", value: true)
            .gte("start_date", value: now)
            .order("start_date", ascending: true)
            .limit(limit)
            .execute()
            .value
        
        return response
    }
    
    /// Full-text arama
    func searchFairs(query: String, limit: Int = 20) async throws -> [Fair] {
        let response: [Fair] = try await client.from("fairs")
            .select()
            .textSearch("name", query: query, config: "turkish")
            .order("start_date", ascending: true)
            .limit(limit)
            .execute()
            .value
        
        return response
    }
}
