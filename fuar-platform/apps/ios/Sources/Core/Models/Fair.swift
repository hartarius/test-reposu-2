import Foundation

/// Fuar modeli - Supabase `fairs` tablosuyla eşleşir
struct Fair: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    let name: String
    let slug: String
    let description: String?
    let startDate: Date
    let endDate: Date
    let venue: String?
    let city: String?
    let countryCode: String?
    let address: String?
    let latitude: Double?
    let longitude: Double?
    let website: String?
    let logoUrl: String?
    let bannerUrl: String?
    let categories: [String]
    let tags: [String]
    let organizerName: String?
    let organizerEmail: String?
    let organizerPhone: String?
    let ticketUrl: String?
    let expectedVisitors: Int?
    let expectedExhibitors: Int?
    let sourceUrl: String?
    let sourceName: String?
    let isVerified: Bool
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, name, slug, description
        case startDate = "start_date"
        case endDate = "end_date"
        case venue, city
        case countryCode = "country_code"
        case address, latitude, longitude, website
        case logoUrl = "logo_url"
        case bannerUrl = "banner_url"
        case categories, tags
        case organizerName = "organizer_name"
        case organizerEmail = "organizer_email"
        case organizerPhone = "organizer_phone"
        case ticketUrl = "ticket_url"
        case expectedVisitors = "expected_visitors"
        case expectedExhibitors = "expected_exhibitors"
        case sourceUrl = "source_url"
        case sourceName = "source_name"
        case isVerified = "is_verified"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

// MARK: - Computed Properties
extension Fair {
    /// Fuarın aktif olup olmadığını kontrol eder
    var isActive: Bool {
        let now = Date()
        return startDate <= now && endDate >= now
    }
    
    /// Fuarın yaklaşan olup olmadığını kontrol eder
    var isUpcoming: Bool {
        return startDate > Date()
    }
    
    /// Fuarın geçmiş olup olmadığını kontrol eder
    var isPast: Bool {
        return endDate < Date()
    }
    
    /// Fuara kalan gün sayısı (negatif ise geçmiş)
    var daysUntilStart: Int {
        Calendar.current.dateComponents([.day], from: Date(), to: startDate).day ?? 0
    }
    
    /// Fuar süresi (gün)
    var durationDays: Int {
        Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 1
    }
    
    /// Formatlanmış tarih aralığı
    var formattedDateRange: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        
        let calendar = Calendar.current
        if calendar.isDate(startDate, equalTo: endDate, toGranularity: .month) {
            formatter.dateFormat = "d"
            let start = formatter.string(from: startDate)
            formatter.dateFormat = "d MMMM yyyy"
            let end = formatter.string(from: endDate)
            return "\(start) - \(end)"
        } else {
            formatter.dateFormat = "d MMMM"
            let start = formatter.string(from: startDate)
            formatter.dateFormat = "d MMMM yyyy"
            let end = formatter.string(from: endDate)
            return "\(start) - \(end)"
        }
    }
    
    /// Konum string'i
    var locationString: String {
        [city, countryCode].compactMap { $0 }.joined(separator: ", ")
    }
}

// MARK: - Sample Data
extension Fair {
    static let sample = Fair(
        id: UUID(),
        name: "İstanbul Mobilya Fuarı 2026",
        slug: "istanbul-mobilya-fuari-2026",
        description: "Türkiye'nin en büyük mobilya ve dekorasyon fuarı",
        startDate: Date().addingTimeInterval(86400 * 30),
        endDate: Date().addingTimeInterval(86400 * 34),
        venue: "İstanbul Fuar Merkezi",
        city: "İstanbul",
        countryCode: "TR",
        address: "Yeşilköy, İstanbul",
        latitude: 40.9833,
        longitude: 28.8167,
        website: "https://example.com",
        logoUrl: nil,
        bannerUrl: nil,
        categories: ["Mobilya", "Dekorasyon"],
        tags: ["premium", "b2b"],
        organizerName: "Fuar Organizasyon A.Ş.",
        organizerEmail: "info@example.com",
        organizerPhone: "+90 212 555 0000",
        ticketUrl: "https://example.com/tickets",
        expectedVisitors: 50000,
        expectedExhibitors: 500,
        sourceUrl: "https://10times.com/example",
        sourceName: "10times",
        isVerified: true,
        createdAt: Date(),
        updatedAt: Date()
    )
}
