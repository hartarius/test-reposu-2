import Foundation

/// Gemini AI servisi - Edge Function üzerinden çalışır
final class GeminiService: Sendable {
    static let shared = GeminiService()
    
    private let session: URLSession
    private let baseURL: String
    
    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)
        self.baseURL = Config.geminiProxyUrl
    }
    
    // MARK: - Natural Language Search
    
    /// Doğal dil sorgusu ile arama
    func naturalLanguageSearch(query: String) async throws -> AISearchResponse {
        let request = try makeRequest(
            action: "search",
            body: ["query": query]
        )
        
        let (data, response) = try await session.data(for: request)
        try validateResponse(response)
        
        return try JSONDecoder().decode(AISearchResponse.self, from: data)
    }
    
    // MARK: - Recommendations
    
    /// Kullanıcı tercihlerine göre fuar önerileri
    func getRecommendations(
        categories: [String],
        countries: [String],
        limit: Int = 10
    ) async throws -> [AIRecommendation] {
        let request = try makeRequest(
            action: "recommend",
            body: [
                "categories": categories,
                "countries": countries,
                "limit": limit
            ] as [String: Any]
        )
        
        let (data, response) = try await session.data(for: request)
        try validateResponse(response)
        
        return try JSONDecoder().decode([AIRecommendation].self, from: data)
    }
    
    // MARK: - Fair Summary
    
    /// Fuar için AI özeti oluştur
    func generateSummary(fair: Fair) async throws -> AISummary {
        let fairData: [String: Any] = [
            "id": fair.id.uuidString,
            "name": fair.name,
            "description": fair.description ?? "",
            "categories": fair.categories,
            "venue": fair.venue ?? "",
            "city": fair.city ?? "",
            "country_code": fair.countryCode ?? "",
            "expected_visitors": fair.expectedVisitors ?? 0,
            "expected_exhibitors": fair.expectedExhibitors ?? 0
        ]
        
        let request = try makeRequest(
            action: "summarize",
            body: ["fair": fairData]
        )
        
        let (data, response) = try await session.data(for: request)
        try validateResponse(response)
        
        return try JSONDecoder().decode(AISummary.self, from: data)
    }
    
    // MARK: - Similar Fairs
    
    /// Benzer fuarları bul
    func findSimilarFairs(fairId: UUID, limit: Int = 5) async throws -> [UUID] {
        let request = try makeRequest(
            action: "similar",
            body: [
                "fair_id": fairId.uuidString,
                "limit": limit
            ] as [String: Any]
        )
        
        let (data, response) = try await session.data(for: request)
        try validateResponse(response)
        
        struct SimilarResponse: Decodable {
            let fairIds: [String]
            
            enum CodingKeys: String, CodingKey {
                case fairIds = "fair_ids"
            }
        }
        
        let result = try JSONDecoder().decode(SimilarResponse.self, from: data)
        return result.fairIds.compactMap { UUID(uuidString: $0) }
    }
    
    // MARK: - Helpers
    
    private func makeRequest(action: String, body: [String: Any]) throws -> URLRequest {
        guard let url = URL(string: baseURL) else {
            throw GeminiError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Auth token ekle (varsa)
        if let session = try? SupabaseManager.shared.client.auth.session {
            request.setValue("Bearer \(session.accessToken)", forHTTPHeaderField: "Authorization")
        }
        
        var requestBody = body
        requestBody["action"] = action
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        return request
    }
    
    private func validateResponse(_ response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw GeminiError.invalidResponse
        }
        
        switch httpResponse.statusCode {
        case 200...299:
            return
        case 401:
            throw GeminiError.unauthorized
        case 429:
            throw GeminiError.rateLimited
        case 500...599:
            throw GeminiError.serverError
        default:
            throw GeminiError.unknown(httpResponse.statusCode)
        }
    }
}

// MARK: - Errors
enum GeminiError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case unauthorized
    case rateLimited
    case serverError
    case unknown(Int)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Geçersiz URL"
        case .invalidResponse:
            return "Geçersiz sunucu yanıtı"
        case .unauthorized:
            return "Yetkilendirme hatası"
        case .rateLimited:
            return "Çok fazla istek. Lütfen bekleyin."
        case .serverError:
            return "Sunucu hatası"
        case .unknown(let code):
            return "Bilinmeyen hata: \(code)"
        }
    }
}
