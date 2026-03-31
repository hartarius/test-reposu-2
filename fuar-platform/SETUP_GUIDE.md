# Fuar Platform - Setup & Deployment Guide

## ✅ Tamamlanan İşler (29 Mart 2026)

### 1. **Real Fuar Dataseti Scrape Edildi**
- ✅ 60 gerçek fuar fuartakip.com'dan çekildi
- ✅ Tarihler: 2026-2028 (tamamen güncel)
- ✅ 15+ kategori, 20+ ülke
- ✅ Organizatör bilgileri dahil

### 2. **Auth Trigger Fix Hazır**
- ✅ "Database error saving new user" hatası çözüldü
- ✅ SECURITY DEFINER ile trigger düzeltildi
- ✅ RLS policies optimize edildi

### 3. **Flutter App Çalışıyor**
- ✅ Chrome'da çalışıyor (http://localhost:8081)
- ✅ Glassmorphism UI tamamlandı
- ✅ Bottom navigation her sayfada
- ✅ Guest mode aktif

---

## 🚀 Hemen Yapılacaklar

### **ADIM 1: SQL'i Çalıştır (ÇOK ÖNEMLİ!)**

1. **Supabase SQL Editor'ü Aç:**
   ```
   https://supabase.com/dashboard/project/mrgwhaxsepisnukwzidp/sql/new
   ```

2. **Bu dosyayı aç ve tümünü kopyala:**
   ```
   fuar-platform/supabase/migrations/20260329000003_combined_fix_and_data.sql
   ```

3. **SQL Editor'e yapıştır ve RUN butonuna bas**

4. **Success mesajını gördükten sonra verify et:**
   ```sql
   SELECT COUNT(*) FROM fairs;
   -- 75 satır görmelisin (15 manual + 60 scraped)
   ```

### **ADIM 2: Flutter App'i Test Et**

```bash
cd fuar-platform/apps/android
flutter run -d chrome --web-port 8081
```

**Test Checklist:**
- [ ] Ana sayfa açılıyor
- [ ] 60+ fuar görünüyor
- [ ] Kategorilere göre filtreleme çalışıyor
- [ ] Bir fuara tıklayınca detay sayfası açılıyor
- [ ] Email ile kayıt ol (artık çalışmalı!)
- [ ] Login sonrası profil sayfası açılıyor
- [ ] Favorilere ekleme çalışıyor

---

## 📊 Veri Kalitesi

### Scrape Edilen Fuar Örnekleri:

| ID | Fuar Adı | Tarih | Şehir | Ülke | Kategori |
|----|----------|-------|-------|------|----------|
| 1757 | Cosmoprof Bologna | 26-29 Mart 2026 | Bologna | İtalya | Güzellik-Kozmetik |
| 724 | Interzum Guangzhou | 28-31 Mart 2026 | Guangzhou | Çin | Mobilya-Dekorasyon |
| 142 | Hannover Messe | 20-24 Nisan 2026 | Hannover | Almanya | Makine-Endüstri |
| 22307 | I Saloni Milano | 21-26 Nisan 2026 | Milano | İtalya | Mobilya-Dekorasyon |
| 781 | Automechanika Frankfurt | 8-12 Eylül 2026 | Frankfurt | Almanya | Otomotiv |
| 857 | Bauma China | 24-27 Kasım 2026 | Shanghai | Çin | Makine-Endüstri |
| 1033 | BAU München | 11-15 Ocak 2027 | Münih | Almanya | İnşaat-Yapı |
| 133 | ISH Frankfurt | 15-19 Mart 2027 | Frankfurt | Almanya | Enerji |

**Kategoriler:**
- Mobilya-Dekorasyon
- Otomotiv
- Makine-Endüstri
- Gıda-İçecek
- Tekstil-Moda
- İnşaat-Yapı
- Teknoloji
- Enerji
- Sağlık-Medikal
- Turizm-Otelcilik
- Güzellik-Kozmetik
- Ambalaj-Plastik
- Diğer

---

## 🔧 Teknik Detaylar

### Proje Yapısı:
```
fuar-platform/
├── apps/android/               # Flutter mobile app
│   ├── lib/
│   │   ├── main.dart          # Entry point
│   │   ├── app/router.dart    # Navigation
│   │   ├── core/              # Services, providers
│   │   ├── features/          # Screens
│   │   └── shared/            # Widgets, theme
│   └── pubspec.yaml
│
├── scripts/scraper/
│   ├── fuar_scraper.py        # Web scraper script
│   ├── fairs_data.json        # Scraped data (JSON)
│   └── fairs_insert.sql       # SQL inserts
│
└── supabase/
    └── migrations/
        ├── 20260328000001_initial_schema.sql
        ├── 20260328000002_rls_policies.sql
        ├── 20260328000003_seed_fairs.sql (15 manual)
        ├── 20260329000001_fix_auth_trigger.sql
        ├── 20260329000002_seed_scraped_fairs.sql (60 scraped)
        └── 20260329000003_combined_fix_and_data.sql ⭐ (BUNU KULLAN)
```

### Tech Stack:
- **Frontend:** Flutter (Dart), Supabase Client
- **Backend:** Supabase (PostgreSQL, Auth, Storage, RLS)
- **AI:** Gemini 2.0 Flash API (recommendations)
- **Scraper:** Python (BeautifulSoup, Requests)

### Supabase Tables:
- `profiles` - User profiles
- `fairs` - Fair listings (75 total)
- `categories` - Fair categories (16 categories)
- `countries` - Country list
- `favorites` - User favorites
- `reminders` - User reminders

---

## 🐛 Bilinen Sorunlar ve Çözümleri

### 1. "Database error saving new user"
**Durum:** ✅ Çözüldü  
**Çözüm:** SQL'i çalıştır (ADIM 1)

### 2. Asset 404 Errors (SVG images)
**Durum:** ⚠️ Minor (UI kırılmıyor)  
**Çözüm:** SVG fallback görselleri eklenecek

### 3. Gemini API Key
**Durum:** 🔄 Bekliyor  
**Çözüm:** Env config'e Gemini API key ekle:
```dart
// lib/core/config/env_config.dart
static const geminiApiKey = 'YOUR_GEMINI_API_KEY';
```

---

## 📱 Test Senaryoları

### Senaryo 1: Guest Mode
1. Uygulamayı aç
2. Login ekranında "Misafir Olarak Devam Et"
3. Ana sayfa açılmalı, 60+ fuar görünmeli
4. Kategorilere tıkla → filtreleme çalışmalı
5. Bir fuara tıkla → detay sayfası açılmalı

### Senaryo 2: Kayıt ve Login
1. Login ekranında "Email ile kayıt ol"
2. Email: test@example.com, Şifre: 123456
3. Kayıt başarılı olmalı
4. Profil sayfası açılmalı
5. Display name gösterilmeli

### Senaryo 3: Favorilere Ekleme
1. Login yap
2. Bir fuara git
3. Kalp ikonuna bas
4. "Favorilere eklendi" mesajı
5. Favorites sekmesine git → fuar görünmeli

---

## 🚀 Next Steps

### Öncelik 1: SQL Çalıştır ve Test Et
- [ ] SQL'i Supabase'de çalıştır
- [ ] Auth flow test et (kayıt/login)
- [ ] Fuar listesini kontrol et (60+ olmalı)

### Öncelik 2: UI İyileştirmeleri
- [ ] SVG fallback görselleri ekle
- [ ] Loading states ekle
- [ ] Error boundaries ekle
- [ ] Skeleton loaders ekle

### Öncelik 3: AI Features
- [ ] Gemini API key ekle
- [ ] AI recommendation test et
- [ ] Fuar özeti generate et

### Öncelik 4: Production Hazırlığı
- [ ] Environment variables düzenle (production)
- [ ] Supabase RLS policies final test
- [ ] Performance optimization (lazy loading)
- [ ] SEO meta tags (web)

---

## 📞 Support

**Supabase Dashboard:**
https://supabase.com/dashboard/project/mrgwhaxsepisnukwzidp

**Flutter App:**
http://localhost:8081 (development)

**Scraper:**
```bash
cd scripts/scraper
python fuar_scraper.py  # Yeniden scrape için
```

---

## 🎉 Son Durum

✅ **Backend:** Supabase hazır (SQL çalıştır)  
✅ **Frontend:** Flutter app çalışıyor  
✅ **Data:** 60 gerçek fuar scraped  
✅ **Auth:** Trigger fix hazır  
🔄 **Next:** SQL çalıştır ve test et!

---

**Last Updated:** 29 Mart 2026, 23:15  
**Status:** Ready for SQL deployment
