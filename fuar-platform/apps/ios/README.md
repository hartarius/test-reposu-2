# Fuar Platform - iOS

AI destekli global fuar takip uygulamasının iOS versiyonu.

## Gereksinimler

- Xcode 15.0+
- iOS 17.0+
- Swift 5.9+

## Kurulum

### 1. Dependencies

Proje Swift Package Manager (SPM) kullanıyor. Xcode otomatik olarak paketleri indirecektir:

- **Supabase Swift SDK** - Backend entegrasyonu
- **Nuke** - Async image loading
- **KeychainAccess** - Güvenli veri saklama
- **Swift Async Algorithms** - Async stream handling

### 2. Environment Variables

`.xcconfig` dosyası oluşturun veya Xcode scheme'de environment variables ekleyin:

```bash
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
```

### 3. Build

```bash
# Terminal'den build
swift build

# Veya Xcode'da aç
open Package.swift
```

## Mimari

**MVVM + Repository Pattern** kullanılıyor:

```
Sources/
├── App/                    # App entry, ContentView
├── Core/
│   ├── Models/             # Data models (Fair, Profile, etc.)
│   ├── Repositories/       # Data access layer
│   ├── Services/           # Business logic (Auth, Gemini)
│   └── Supabase/           # Supabase client config
├── Features/
│   ├── Auth/               # Login, Sign Up
│   ├── Explore/            # Main discovery screen
│   ├── Search/             # AI-powered search
│   ├── Favorites/          # Saved fairs & reminders
│   ├── Profile/            # Settings & preferences
│   └── FairDetail/         # Fair detail view
└── Shared/
    └── Components/         # Reusable UI components
```

## Özellikler

- [x] Email/Password authentication
- [x] Apple Sign In
- [x] Google Sign In
- [x] Magic Link login
- [x] Fuar keşfet & filtrele
- [x] AI destekli doğal dil arama
- [x] Favorilere ekleme
- [x] Hatırlatıcı oluşturma
- [x] AI fuar özetleri
- [x] Harita entegrasyonu
- [x] Profil tercihleri
- [x] Push notification ayarları

## Test

```bash
swift test
```

## Notlar

- iOS 17+ gerektiriyor (SwiftUI modern API'ları için)
- Supabase projesinin kurulu olması gerekiyor
- Gemini API için Edge Function deploy edilmeli
