import Foundation

/// Gemini API yanıtları için modeller

// MARK: - AI Search Response
struct AISearchResponse: Codable, Sendable {
    let query: String
    let interpretation: String
    let filters: AISearchFilters
    let suggestions: [String]
}

struct AISearchFilters: Codable, Sendable {
    let categories: [String]?
    let countries: [String]?
    let dateRange: AIDateRange?
    let keywords: [String]?
    
    enum CodingKeys: String, CodingKey {
        case categories, countries
        case dateRange = "date_range"
        case keywords
    }
}

struct AIDateRange: Codable, Sendable {
    let start: String?
    let end: String?
}

// MARK: - AI Recommendation Response
struct AIRecommendation: Identifiable, Codable, Sendable {
    let id: UUID
    let fairId: UUID
    let score: Double
    let reason: String
    let matchedCategories: [String]
    let matchedCountries: [String]
    
    enum CodingKeys: String, CodingKey {
        case id
        case fairId = "fair_id"
        case score, reason
        case matchedCategories = "matched_categories"
        case matchedCountries = "matched_countries"
    }
    
    init(id: UUID = UUID(), fairId: UUID, score: Double, reason: String, matchedCategories: [String] = [], matchedCountries: [String] = []) {
        self.id = id
        self.fairId = fairId
        self.score = score
        self.reason = reason
        self.matchedCategories = matchedCategories
        self.matchedCountries = matchedCountries
    }
}

// MARK: - AI Summary Response
struct AISummary: Codable, Sendable {
    let fairId: UUID
    let summary: String
    let highlights: [String]
    let targetAudience: [String]
    let competitorEvents: [String]?
    let generatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case fairId = "fair_id"
        case summary, highlights
        case targetAudience = "target_audience"
        case competitorEvents = "competitor_events"
        case generatedAt = "generated_at"
    }
}

// MARK: - Sample Data
extension AISearchResponse {
    static let sample = AISearchResponse(
        query: "Almanya'da teknoloji fuarları",
        interpretation: "Almanya'da düzenlenen teknoloji ve yazılım fuarlarını arıyorsunuz",
        filters: AISearchFilters(
            categories: ["Teknoloji", "Yazılım"],
            countries: ["DE"],
            dateRange: nil,
            keywords: ["tech", "software"]
        ),
        suggestions: ["CeBIT", "IFA Berlin", "Hannover Messe"]
    )
}

extension AIRecommendation {
    static let sample = AIRecommendation(
        fairId: UUID(),
        score: 0.92,
        reason: "Teknoloji ve otomotiv ilgi alanlarınıza uygun, yaklaşan bir fuar",
        matchedCategories: ["Teknoloji"],
        matchedCountries: ["DE"]
    )
}

extension AISummary {
    static let sample = AISummary(
        fairId: UUID(),
        summary: "Bu fuar, sektörün önde gelen oyuncularını bir araya getiren uluslararası bir etkinliktir.",
        highlights: ["500+ katılımcı", "30+ ülke", "B2B networking"],
        targetAudience: ["Üreticiler", "Distribütörler", "Perakendeciler"],
        competitorEvents: ["Rakip Fuar A", "Rakip Fuar B"],
        generatedAt: Date()
    )
}
