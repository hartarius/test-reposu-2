import Foundation

/// Favori modeli - Supabase `favorites` tablosuyla eşleşir
struct Favorite: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    let userId: UUID
    let fairId: UUID
    let notes: String?
    let createdAt: Date
    
    // İlişkili fuar (join ile gelir)
    var fair: Fair?
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case fairId = "fair_id"
        case notes
        case createdAt = "created_at"
        case fair = "fairs" // Supabase join alias
    }
}

// MARK: - Sample Data
extension Favorite {
    static let sample = Favorite(
        id: UUID(),
        userId: UUID(),
        fairId: UUID(),
        notes: "Önemli iş bağlantıları için",
        createdAt: Date(),
        fair: Fair.sample
    )
}

/// Hatırlatıcı modeli - Supabase `reminders` tablosuyla eşleşir
struct Reminder: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    let userId: UUID
    let fairId: UUID
    let remindAt: Date
    var isSent: Bool
    var sentAt: Date?
    let createdAt: Date
    
    // İlişkili fuar (join ile gelir)
    var fair: Fair?
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case fairId = "fair_id"
        case remindAt = "remind_at"
        case isSent = "is_sent"
        case sentAt = "sent_at"
        case createdAt = "created_at"
        case fair = "fairs" // Supabase join alias
    }
}

// MARK: - Computed Properties
extension Reminder {
    /// Hatırlatıcıya kalan süre
    var timeUntilReminder: TimeInterval {
        remindAt.timeIntervalSince(Date())
    }
    
    /// Hatırlatıcının geçmiş olup olmadığı
    var isPast: Bool {
        remindAt < Date()
    }
    
    /// Formatlanmış hatırlatma zamanı
    var formattedRemindAt: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.unitsStyle = .full
        return formatter.localizedString(for: remindAt, relativeTo: Date())
    }
}

// MARK: - Sample Data
extension Reminder {
    static let sample = Reminder(
        id: UUID(),
        userId: UUID(),
        fairId: UUID(),
        remindAt: Date().addingTimeInterval(86400 * 7),
        isSent: false,
        sentAt: nil,
        createdAt: Date(),
        fair: Fair.sample
    )
}
