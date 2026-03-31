import XCTest
@testable import FuarPlatform

final class FuarPlatformTests: XCTestCase {
    
    // MARK: - Fair Model Tests
    
    func testFairDateFormatting() {
        let calendar = Calendar.current
        let startDate = calendar.date(from: DateComponents(year: 2026, month: 4, day: 15))!
        let endDate = calendar.date(from: DateComponents(year: 2026, month: 4, day: 18))!
        
        let fair = Fair(
            id: UUID(),
            name: "Test Fair",
            slug: "test-fair",
            description: nil,
            startDate: startDate,
            endDate: endDate,
            venue: nil,
            city: "Istanbul",
            countryCode: "TR",
            address: nil,
            latitude: nil,
            longitude: nil,
            website: nil,
            logoUrl: nil,
            bannerUrl: nil,
            categories: ["Tech"],
            tags: [],
            organizerName: nil,
            organizerEmail: nil,
            organizerPhone: nil,
            ticketUrl: nil,
            expectedVisitors: nil,
            expectedExhibitors: nil,
            sourceUrl: nil,
            sourceName: nil,
            isVerified: true,
            createdAt: Date(),
            updatedAt: Date()
        )
        
        XCTAssertEqual(fair.durationDays, 3)
        XCTAssertEqual(fair.locationString, "Istanbul, TR")
    }
    
    func testFairStatusUpcoming() {
        let futureDate = Date().addingTimeInterval(86400 * 30) // 30 days from now
        let fair = createFair(startDate: futureDate, endDate: futureDate.addingTimeInterval(86400 * 3))
        
        XCTAssertTrue(fair.isUpcoming)
        XCTAssertFalse(fair.isActive)
        XCTAssertFalse(fair.isPast)
    }
    
    func testFairStatusActive() {
        let now = Date()
        let fair = createFair(
            startDate: now.addingTimeInterval(-86400), // Started yesterday
            endDate: now.addingTimeInterval(86400)      // Ends tomorrow
        )
        
        XCTAssertFalse(fair.isUpcoming)
        XCTAssertTrue(fair.isActive)
        XCTAssertFalse(fair.isPast)
    }
    
    func testFairStatusPast() {
        let pastDate = Date().addingTimeInterval(-86400 * 30) // 30 days ago
        let fair = createFair(startDate: pastDate, endDate: pastDate.addingTimeInterval(86400 * 3))
        
        XCTAssertFalse(fair.isUpcoming)
        XCTAssertFalse(fair.isActive)
        XCTAssertTrue(fair.isPast)
    }
    
    // MARK: - Profile Model Tests
    
    func testProfileDisplayName() {
        let profile1 = Profile(id: UUID(), email: "test@example.com", fullName: "John Doe")
        XCTAssertEqual(profile1.displayName, "John Doe")
        
        let profile2 = Profile(id: UUID(), email: "test@example.com", fullName: nil)
        XCTAssertEqual(profile2.displayName, "test")
        
        let profile3 = Profile(id: UUID(), email: nil, fullName: nil)
        XCTAssertEqual(profile3.displayName, "Kullanıcı")
    }
    
    func testProfileInitials() {
        let profile1 = Profile(id: UUID(), fullName: "John Doe")
        XCTAssertEqual(profile1.initials, "JD")
        
        let profile2 = Profile(id: UUID(), fullName: "Alice")
        XCTAssertEqual(profile2.initials, "AL")
    }
    
    func testProfileCompletionPercentage() {
        let emptyProfile = Profile(id: UUID())
        XCTAssertEqual(emptyProfile.completionPercentage, 20) // Only notifications enabled by default
        
        let fullProfile = Profile(
            id: UUID(),
            fullName: "John Doe",
            avatarUrl: "https://example.com/avatar.jpg",
            preferredCategories: ["Tech"],
            preferredCountries: ["TR"],
            notificationsEnabled: true
        )
        XCTAssertEqual(fullProfile.completionPercentage, 100)
    }
    
    // MARK: - Country Model Tests
    
    func testCountryFlagEmoji() {
        let turkey = Country(
            id: UUID(),
            code: "TR",
            name: "Turkey",
            nameTr: "Türkiye",
            continent: "Europe",
            fairCount: 100,
            createdAt: Date()
        )
        XCTAssertEqual(turkey.flagEmoji, "🇹🇷")
        
        let germany = Country(
            id: UUID(),
            code: "DE",
            name: "Germany",
            nameTr: "Almanya",
            continent: "Europe",
            fairCount: 200,
            createdAt: Date()
        )
        XCTAssertEqual(germany.flagEmoji, "🇩🇪")
    }
    
    // MARK: - Reminder Model Tests
    
    func testReminderStatus() {
        let futureReminder = Reminder(
            id: UUID(),
            userId: UUID(),
            fairId: UUID(),
            remindAt: Date().addingTimeInterval(86400),
            isSent: false,
            sentAt: nil,
            createdAt: Date()
        )
        XCTAssertFalse(futureReminder.isPast)
        XCTAssertGreaterThan(futureReminder.timeUntilReminder, 0)
        
        let pastReminder = Reminder(
            id: UUID(),
            userId: UUID(),
            fairId: UUID(),
            remindAt: Date().addingTimeInterval(-86400),
            isSent: true,
            sentAt: Date().addingTimeInterval(-86400),
            createdAt: Date().addingTimeInterval(-86400 * 2)
        )
        XCTAssertTrue(pastReminder.isPast)
    }
    
    // MARK: - Helpers
    
    private func createFair(startDate: Date, endDate: Date) -> Fair {
        Fair(
            id: UUID(),
            name: "Test Fair",
            slug: "test-fair",
            description: nil,
            startDate: startDate,
            endDate: endDate,
            venue: nil,
            city: nil,
            countryCode: nil,
            address: nil,
            latitude: nil,
            longitude: nil,
            website: nil,
            logoUrl: nil,
            bannerUrl: nil,
            categories: [],
            tags: [],
            organizerName: nil,
            organizerEmail: nil,
            organizerPhone: nil,
            ticketUrl: nil,
            expectedVisitors: nil,
            expectedExhibitors: nil,
            sourceUrl: nil,
            sourceName: nil,
            isVerified: false,
            createdAt: Date(),
            updatedAt: Date()
        )
    }
}
