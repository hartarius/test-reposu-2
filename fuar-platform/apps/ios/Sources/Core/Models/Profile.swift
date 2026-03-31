import Foundation

/// Kullanıcı profili modeli - Supabase `profiles` tablosuyla eşleşir
struct Profile: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var email: String?
    var fullName: String?
    var avatarUrl: String?
    var preferredCategories: [String]
    var preferredCountries: [String]
    var notificationsEnabled: Bool
    var reminderDaysBefore: Int
    var language: String
    var timezone: String
    let createdAt: Date
    var updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, email
        case fullName = "full_name"
        case avatarUrl = "avatar_url"
        case preferredCategories = "preferred_categories"
        case preferredCountries = "preferred_countries"
        case notificationsEnabled = "notifications_enabled"
        case reminderDaysBefore = "reminder_days_before"
        case language, timezone
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    init(
        id: UUID,
        email: String? = nil,
        fullName: String? = nil,
        avatarUrl: String? = nil,
        preferredCategories: [String] = [],
        preferredCountries: [String] = [],
        notificationsEnabled: Bool = true,
        reminderDaysBefore: Int = 7,
        language: String = "tr",
        timezone: String = "Europe/Istanbul",
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.email = email
        self.fullName = fullName
        self.avatarUrl = avatarUrl
        self.preferredCategories = preferredCategories
        self.preferredCountries = preferredCountries
        self.notificationsEnabled = notificationsEnabled
        self.reminderDaysBefore = reminderDaysBefore
        self.language = language
        self.timezone = timezone
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - Computed Properties
extension Profile {
    /// Kullanıcının görünen adı
    var displayName: String {
        fullName ?? email?.components(separatedBy: "@").first ?? "Kullanıcı"
    }
    
    /// Kullanıcının baş harfleri (avatar placeholder için)
    var initials: String {
        let name = displayName
        let components = name.components(separatedBy: " ")
        if components.count >= 2 {
            return String(components[0].prefix(1) + components[1].prefix(1)).uppercased()
        }
        return String(name.prefix(2)).uppercased()
    }
    
    /// Profil tamamlanma yüzdesi
    var completionPercentage: Int {
        var completed = 0
        let total = 5
        
        if fullName != nil && !fullName!.isEmpty { completed += 1 }
        if !preferredCategories.isEmpty { completed += 1 }
        if !preferredCountries.isEmpty { completed += 1 }
        if avatarUrl != nil { completed += 1 }
        if notificationsEnabled { completed += 1 }
        
        return (completed * 100) / total
    }
}

// MARK: - Sample Data
extension Profile {
    static let sample = Profile(
        id: UUID(),
        email: "mert@example.com",
        fullName: "Mert Aktas",
        avatarUrl: nil,
        preferredCategories: ["Teknoloji", "Otomotiv"],
        preferredCountries: ["TR", "DE", "US"],
        notificationsEnabled: true,
        reminderDaysBefore: 7,
        language: "tr",
        timezone: "Europe/Istanbul"
    )
}
