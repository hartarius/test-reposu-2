import Foundation

/// Kategori modeli - Supabase `categories` tablosuyla eşleşir
struct Category: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    let name: String
    let slug: String
    let icon: String?
    let parentId: UUID?
    let fairCount: Int
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, name, slug, icon
        case parentId = "parent_id"
        case fairCount = "fair_count"
        case createdAt = "created_at"
    }
}

// MARK: - Computed Properties
extension Category {
    /// SF Symbol adı (fallback ile)
    var symbolName: String {
        icon ?? categorySymbolMap[slug] ?? "folder.fill"
    }
    
    /// Kategori için önceden tanımlı semboller
    private var categorySymbolMap: [String: String] {
        [
            "teknoloji": "laptopcomputer",
            "technology": "laptopcomputer",
            "otomotiv": "car.fill",
            "automotive": "car.fill",
            "gida": "fork.knife",
            "food": "fork.knife",
            "tekstil": "tshirt.fill",
            "textile": "tshirt.fill",
            "saglik": "heart.fill",
            "health": "heart.fill",
            "insaat": "building.2.fill",
            "construction": "building.2.fill",
            "enerji": "bolt.fill",
            "energy": "bolt.fill",
            "tarim": "leaf.fill",
            "agriculture": "leaf.fill",
            "mobilya": "sofa.fill",
            "furniture": "sofa.fill",
            "turizm": "airplane",
            "tourism": "airplane",
            "egitim": "book.fill",
            "education": "book.fill",
            "finans": "banknote.fill",
            "finance": "banknote.fill",
        ]
    }
}

// MARK: - Sample Data
extension Category {
    static let samples: [Category] = [
        Category(id: UUID(), name: "Teknoloji", slug: "teknoloji", icon: nil, parentId: nil, fairCount: 120, createdAt: Date()),
        Category(id: UUID(), name: "Otomotiv", slug: "otomotiv", icon: nil, parentId: nil, fairCount: 85, createdAt: Date()),
        Category(id: UUID(), name: "Gıda", slug: "gida", icon: nil, parentId: nil, fairCount: 95, createdAt: Date()),
        Category(id: UUID(), name: "Tekstil", slug: "tekstil", icon: nil, parentId: nil, fairCount: 65, createdAt: Date()),
        Category(id: UUID(), name: "Sağlık", slug: "saglik", icon: nil, parentId: nil, fairCount: 72, createdAt: Date()),
    ]
}

/// Ülke modeli - Supabase `countries` tablosuyla eşleşir
struct Country: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    let code: String
    let name: String
    let nameTr: String?
    let continent: String?
    let fairCount: Int
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, code, name
        case nameTr = "name_tr"
        case continent
        case fairCount = "fair_count"
        case createdAt = "created_at"
    }
}

// MARK: - Computed Properties
extension Country {
    /// Türkçe veya İngilizce isim
    var displayName: String {
        nameTr ?? name
    }
    
    /// Ülke bayrağı emoji
    var flagEmoji: String {
        let base: UInt32 = 127397
        var emoji = ""
        for scalar in code.uppercased().unicodeScalars {
            if let flagScalar = UnicodeScalar(base + scalar.value) {
                emoji.append(String(flagScalar))
            }
        }
        return emoji
    }
}

// MARK: - Sample Data
extension Country {
    static let samples: [Country] = [
        Country(id: UUID(), code: "TR", name: "Turkey", nameTr: "Türkiye", continent: "Europe", fairCount: 450, createdAt: Date()),
        Country(id: UUID(), code: "DE", name: "Germany", nameTr: "Almanya", continent: "Europe", fairCount: 620, createdAt: Date()),
        Country(id: UUID(), code: "US", name: "United States", nameTr: "Amerika Birleşik Devletleri", continent: "North America", fairCount: 890, createdAt: Date()),
        Country(id: UUID(), code: "CN", name: "China", nameTr: "Çin", continent: "Asia", fairCount: 750, createdAt: Date()),
        Country(id: UUID(), code: "AE", name: "United Arab Emirates", nameTr: "Birleşik Arap Emirlikleri", continent: "Asia", fairCount: 280, createdAt: Date()),
    ]
}
