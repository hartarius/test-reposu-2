# Global Fuar Takip Platformu

Dünya genelindeki fuarları takip etmenizi sağlayan, AI destekli mobil uygulama platformu.

## Özellikler

- **Global Fuar Veritabanı**: 100.000+ fuar verisi (10times, EventsEye, fuartakip.com)
- **AI Destekli Öneriler**: Sektörünüze uygun fuar önerileri (Gemini AI)
- **Doğal Dil Arama**: "Almanya'da Nisan ayında tekstil fuarları" gibi aramalar
- **Favoriler & Hatırlatıcılar**: Fuarlarınızı kaydedin, bildirim alın
- **Çoklu Platform**: iOS (Swift/SwiftUI) + Android (Flutter)

## Mimari

```
┌─────────────────────────────────────────────────────────────┐
│                      SUPABASE (Backend)                      │
│  PostgreSQL + Auth + Edge Functions + Realtime              │
└─────────────────────────────────────────────────────────────┘
         │                    │                    │
         ▼                    ▼                    ▼
┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐
│     iOS App     │  │   Android App   │  │     Scraper     │
│  Swift/SwiftUI  │  │     Flutter     │  │ Crawlee+Playwright│
└─────────────────┘  └─────────────────┘  └─────────────────┘
```

## Kurulum

### Gereksinimler

- Node.js 20+
- Flutter 3.19+
- Xcode 15+ (iOS için)
- Supabase hesabı

### Supabase Kurulumu

1. Supabase projesini oluşturun
2. Migration'ları çalıştırın:
   ```bash
   cd supabase
   supabase db push
   ```
3. Edge Functions'ları deploy edin:
   ```bash
   supabase functions deploy gemini-proxy
   supabase functions deploy send-reminders
   ```

### Scraper Kurulumu

```bash
cd packages/scraper
cp .env.example .env
# .env dosyasını düzenleyin

npm install
npx playwright install firefox
npm run start
```

### Flutter (Android) Kurulumu

```bash
cd apps/android
flutter pub get
flutter run
```

### iOS Kurulumu

```bash
cd apps/ios/FairTracker
open FairTracker.xcodeproj
# Xcode'da çalıştırın
```

## Ortam Değişkenleri

### Supabase Edge Functions

```
GEMINI_API_KEY=your-gemini-api-key
```

### Scraper

```
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
```

### GitHub Secrets

| Secret | Açıklama |
|--------|----------|
| `SUPABASE_URL` | Supabase proje URL'i |
| `SUPABASE_SERVICE_ROLE_KEY` | Supabase service role key |
| `ANDROID_KEYSTORE_BASE64` | Android signing keystore (base64) |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore şifresi |
| `ANDROID_KEY_ALIAS` | Key alias |
| `ANDROID_KEY_PASSWORD` | Key şifresi |
| `APPLE_CERTIFICATE_BASE64` | Apple distribution certificate (base64) |
| `APPLE_CERTIFICATE_PASSWORD` | Certificate şifresi |
| `APPLE_PROVISIONING_PROFILE_BASE64` | Provisioning profile (base64) |

## Proje Yapısı

```
fuar-platform/
├── apps/
│   ├── ios/              # Swift/SwiftUI iOS app
│   └── android/          # Flutter Android app
├── packages/
│   └── scraper/          # Veri çekme pipeline
├── supabase/
│   ├── migrations/       # Database schema
│   └── functions/        # Edge Functions
├── .github/
│   └── workflows/        # CI/CD pipelines
└── docs/                 # Dokümantasyon
```

## API Kullanımı

### Fuar Listesi
```typescript
const { data: fairs } = await supabase
  .from('fairs')
  .select('*')
  .eq('status', 'active')
  .gte('start_date', today)
  .order('start_date', { ascending: true })
  .limit(20)
```

### AI Öneri
```typescript
const response = await supabase.functions.invoke('gemini-proxy', {
  body: {
    action: 'recommend',
    prompt: 'Tekstil sektöründe çalışıyorum',
    context: { fairs: fairList }
  }
})
```

### Doğal Dil Arama
```typescript
const response = await supabase.functions.invoke('gemini-proxy', {
  body: {
    action: 'search',
    prompt: 'Almanya\'da Nisan ayında teknoloji fuarları'
  }
})
```

## Maliyet

| Servis | Plan | Aylık |
|--------|------|-------|
| Supabase | Free/Pro | $0-25 |
| Gemini API | Free Tier | $0 |
| GitHub Actions | Free | $0 |
| Apple Developer | Yıllık | ~$8 |
| **Toplam** | | **$8-33** |

## Katkıda Bulunma

1. Fork'layın
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Commit'leyin (`git commit -m 'Add amazing feature'`)
4. Push'layın (`git push origin feature/amazing-feature`)
5. Pull Request açın

## Lisans

MIT License - detaylar için [LICENSE](LICENSE) dosyasına bakın.
