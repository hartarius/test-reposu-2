import Foundation
import Supabase

/// Supabase bağlantı yöneticisi - Singleton pattern
final class SupabaseManager: Sendable {
    static let shared = SupabaseManager()
    
    private(set) var client: SupabaseClient!
    
    private init() {}
    
    /// Supabase client'ı başlat
    func initialize() {
        let supabaseURL = URL(string: Config.supabaseUrl)!
        client = SupabaseClient(
            supabaseURL: supabaseURL,
            supabaseKey: Config.supabaseAnonKey,
            options: SupabaseClientOptions(
                db: .init(encoder: encoder, decoder: decoder),
                auth: .init(redirectToURL: URL(string: "fuarplatform://auth-callback"))
            )
        )
    }
    
    // MARK: - JSON Coding
    private var encoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.keyEncodingStrategy = .convertToSnakeCase
        return encoder
    }
    
    private var decoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }
}

// MARK: - Configuration
enum Config {
    // TODO: Bu değerleri .xcconfig veya environment'tan al
    static let supabaseUrl = ProcessInfo.processInfo.environment["SUPABASE_URL"] ?? "https://your-project.supabase.co"
    static let supabaseAnonKey = ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"] ?? "your-anon-key"
    static let geminiApiKey = ProcessInfo.processInfo.environment["GEMINI_API_KEY"] ?? ""
    
    // Edge Function URLs
    static var geminiProxyUrl: String {
        "\(supabaseUrl)/functions/v1/gemini-proxy"
    }
}
