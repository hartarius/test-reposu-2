import Foundation
import Supabase

/// Hatırlatıcılar için repository
final class ReminderRepository: Sendable {
    static let shared = ReminderRepository()
    
    private var client: SupabaseClient {
        SupabaseManager.shared.client
    }
    
    private init() {}
    
    // MARK: - Fetch Methods
    
    /// Kullanıcının tüm hatırlatıcılarını getir
    func getReminders() async throws -> [Reminder] {
        guard let userId = try await client.auth.session.user.id else {
            throw ReminderError.notAuthenticated
        }
        
        let response: [Reminder] = try await client.from("reminders")
            .select("*, fairs(*)")
            .eq("user_id", value: userId.uuidString)
            .order("remind_at", ascending: true)
            .execute()
            .value
        
        return response
    }
    
    /// Yaklaşan hatırlatıcıları getir
    func getUpcomingReminders(limit: Int = 10) async throws -> [Reminder] {
        guard let userId = try await client.auth.session.user.id else {
            throw ReminderError.notAuthenticated
        }
        
        let now = ISO8601DateFormatter().string(from: Date())
        
        let response: [Reminder] = try await client.from("reminders")
            .select("*, fairs(*)")
            .eq("user_id", value: userId.uuidString)
            .eq("is_sent", value: false)
            .gte("remind_at", value: now)
            .order("remind_at", ascending: true)
            .limit(limit)
            .execute()
            .value
        
        return response
    }
    
    /// Bir fuar için hatırlatıcı var mı?
    func getReminder(fairId: UUID) async throws -> Reminder? {
        guard let userId = try await client.auth.session.user.id else {
            return nil
        }
        
        let response: [Reminder] = try await client.from("reminders")
            .select("*, fairs(*)")
            .eq("user_id", value: userId.uuidString)
            .eq("fair_id", value: fairId.uuidString)
            .limit(1)
            .execute()
            .value
        
        return response.first
    }
    
    // MARK: - Mutation Methods
    
    /// Hatırlatıcı oluştur
    @discardableResult
    func createReminder(fairId: UUID, remindAt: Date) async throws -> Reminder {
        guard let userId = try await client.auth.session.user.id else {
            throw ReminderError.notAuthenticated
        }
        
        let newReminder = [
            "user_id": userId.uuidString,
            "fair_id": fairId.uuidString,
            "remind_at": ISO8601DateFormatter().string(from: remindAt)
        ]
        
        let response: Reminder = try await client.from("reminders")
            .insert(newReminder)
            .select("*, fairs(*)")
            .single()
            .execute()
            .value
        
        return response
    }
    
    /// Hatırlatıcıyı güncelle
    func updateReminder(id: UUID, remindAt: Date) async throws {
        try await client.from("reminders")
            .update(["remind_at": ISO8601DateFormatter().string(from: remindAt)])
            .eq("id", value: id.uuidString)
            .execute()
    }
    
    /// Hatırlatıcıyı sil
    func deleteReminder(id: UUID) async throws {
        try await client.from("reminders")
            .delete()
            .eq("id", value: id.uuidString)
            .execute()
    }
    
    /// Fuar için hatırlatıcıyı sil
    func deleteReminder(fairId: UUID) async throws {
        guard let userId = try await client.auth.session.user.id else {
            throw ReminderError.notAuthenticated
        }
        
        try await client.from("reminders")
            .delete()
            .eq("user_id", value: userId.uuidString)
            .eq("fair_id", value: fairId.uuidString)
            .execute()
    }
    
    /// Hatırlatıcı oluştur veya güncelle
    @discardableResult
    func setReminder(fairId: UUID, daysBefore: Int, fairStartDate: Date) async throws -> Reminder {
        let remindAt = Calendar.current.date(byAdding: .day, value: -daysBefore, to: fairStartDate)!
        
        // Mevcut hatırlatıcı var mı kontrol et
        if let existing = try await getReminder(fairId: fairId) {
            try await updateReminder(id: existing.id, remindAt: remindAt)
            var updated = existing
            // Note: In real app, we'd refetch
            return updated
        } else {
            return try await createReminder(fairId: fairId, remindAt: remindAt)
        }
    }
}

// MARK: - Errors
enum ReminderError: Error, LocalizedError {
    case notAuthenticated
    case alreadyExists
    case notFound
    case invalidDate
    
    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "Hatırlatıcı eklemek için giriş yapmalısınız"
        case .alreadyExists:
            return "Bu fuar için zaten bir hatırlatıcı var"
        case .notFound:
            return "Hatırlatıcı bulunamadı"
        case .invalidDate:
            return "Geçersiz tarih"
        }
    }
}
