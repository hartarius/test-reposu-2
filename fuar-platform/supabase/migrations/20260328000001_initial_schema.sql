-- ============================================
-- GLOBAL FUAR PLATFORM - Initial Schema
-- Production-ready database structure
-- ============================================

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================
-- CORE TABLES
-- ============================================

-- Fuarlar (Ana tablo)
CREATE TABLE fairs (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    
    -- Temel bilgiler
    name TEXT NOT NULL,
    slug TEXT UNIQUE NOT NULL,
    description TEXT,
    
    -- Tarihler
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    
    -- Lokasyon
    country_code CHAR(2) NOT NULL,  -- ISO 3166-1
    city TEXT NOT NULL,
    venue TEXT,
    address TEXT,
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    
    -- Kategoriler (array + GIN index)
    categories TEXT[] NOT NULL DEFAULT '{}',
    
    -- AI Generated
    ai_summary TEXT,
    ai_keywords TEXT[],
    
    -- Meta
    website_url TEXT,
    logo_url TEXT,
    
    -- Source tracking (deduplication icin)
    source TEXT NOT NULL,  -- '10times', 'eventseye', 'fuartakip'
    source_id TEXT NOT NULL,
    source_url TEXT,
    source_hash TEXT,  -- Content hash for change detection
    
    -- Status
    status TEXT DEFAULT 'active' CHECK (status IN ('active', 'cancelled', 'postponed', 'completed')),
    is_verified BOOLEAN DEFAULT FALSE,
    
    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    last_scraped_at TIMESTAMPTZ,
    
    -- Unique constraint for deduplication
    CONSTRAINT unique_source_fair UNIQUE (source, source_id)
);

-- Dedupe tablosu (fuzzy matching icin)
CREATE TABLE fair_fingerprints (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    fair_id BIGINT REFERENCES fairs(id) ON DELETE CASCADE,
    fingerprint TEXT NOT NULL,  -- normalized: lowercase(name + city + year)
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(fingerprint)
);

-- Kullanici profilleri
CREATE TABLE profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    
    -- Kisisel
    display_name TEXT,
    avatar_url TEXT,
    
    -- Tercihler
    preferred_categories TEXT[] DEFAULT '{}',
    preferred_countries TEXT[] DEFAULT '{}',
    preferred_cities TEXT[] DEFAULT '{}',
    
    -- Bildirim ayarlari
    notification_settings JSONB DEFAULT '{
        "email_new_fairs": true,
        "email_reminders": true,
        "push_enabled": true,
        "reminder_days_before": 7
    }'::JSONB,
    
    -- Meta
    language TEXT DEFAULT 'tr',
    timezone TEXT DEFAULT 'Europe/Istanbul',
    
    -- Device tokens (push notifications)
    fcm_token TEXT,  -- Android
    apns_token TEXT, -- iOS
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Favoriler
CREATE TABLE favorites (
    user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
    fair_id BIGINT REFERENCES fairs(id) ON DELETE CASCADE,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (user_id, fair_id)
);

-- Hatirlaticilar
CREATE TABLE reminders (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
    fair_id BIGINT REFERENCES fairs(id) ON DELETE CASCADE,
    remind_at TIMESTAMPTZ NOT NULL,
    reminder_type TEXT DEFAULT 'push' CHECK (reminder_type IN ('push', 'email', 'both')),
    is_sent BOOLEAN DEFAULT FALSE,
    sent_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, fair_id, remind_at)
);

-- API kullanim takibi (rate limiting)
CREATE TABLE api_usage (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id),
    endpoint TEXT NOT NULL,
    tokens_used INTEGER DEFAULT 0,
    request_metadata JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Scraper log (monitoring)
CREATE TABLE scraper_runs (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source TEXT NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('running', 'completed', 'failed')),
    fairs_found INTEGER DEFAULT 0,
    fairs_new INTEGER DEFAULT 0,
    fairs_updated INTEGER DEFAULT 0,
    fairs_skipped INTEGER DEFAULT 0,
    error_message TEXT,
    metadata JSONB,
    started_at TIMESTAMPTZ DEFAULT NOW(),
    completed_at TIMESTAMPTZ
);

-- Arama gecmisi (oneri sistemi icin)
CREATE TABLE search_history (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
    query TEXT NOT NULL,
    filters JSONB,
    results_count INTEGER,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Ulke referans tablosu
CREATE TABLE countries (
    code CHAR(2) PRIMARY KEY,
    name_en TEXT NOT NULL,
    name_tr TEXT,
    continent TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Kategori referans tablosu
CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    slug TEXT UNIQUE NOT NULL,
    name_en TEXT NOT NULL,
    name_tr TEXT,
    parent_id INTEGER REFERENCES categories(id),
    icon TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- INDEXES (Kritik Performans!)
-- ============================================

-- Fairs search indexes
CREATE INDEX idx_fairs_dates ON fairs (start_date, end_date);
CREATE INDEX idx_fairs_country ON fairs (country_code);
CREATE INDEX idx_fairs_city ON fairs (city);
CREATE INDEX idx_fairs_status ON fairs (status) WHERE status = 'active';
CREATE INDEX idx_fairs_categories ON fairs USING GIN (categories);
CREATE INDEX idx_fairs_source ON fairs (source, source_id);
CREATE INDEX idx_fairs_slug ON fairs (slug);
CREATE INDEX idx_fairs_updated ON fairs (updated_at DESC);

-- Full-text search
CREATE INDEX idx_fairs_search ON fairs USING GIN (
    to_tsvector('simple', coalesce(name, '') || ' ' || coalesce(description, '') || ' ' || coalesce(city, ''))
);

-- Fingerprints
CREATE INDEX idx_fingerprints_fair ON fair_fingerprints (fair_id);

-- User preferences
CREATE INDEX idx_profiles_categories ON profiles USING GIN (preferred_categories);
CREATE INDEX idx_profiles_countries ON profiles USING GIN (preferred_countries);

-- Favorites
CREATE INDEX idx_favorites_user ON favorites (user_id);
CREATE INDEX idx_favorites_fair ON favorites (fair_id);

-- Reminders (cron job icin)
CREATE INDEX idx_reminders_pending ON reminders (remind_at) 
    WHERE is_sent = FALSE;
CREATE INDEX idx_reminders_user ON reminders (user_id);

-- API usage (rate limiting)
CREATE INDEX idx_api_usage_user_time ON api_usage (user_id, created_at DESC);
CREATE INDEX idx_api_usage_endpoint ON api_usage (endpoint, created_at DESC);

-- Search history
CREATE INDEX idx_search_history_user ON search_history (user_id, created_at DESC);

-- Scraper runs
CREATE INDEX idx_scraper_runs_source ON scraper_runs (source, started_at DESC);

-- ============================================
-- FUNCTIONS & TRIGGERS
-- ============================================

-- Auto-update updated_at
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_fairs_updated_at
    BEFORE UPDATE ON fairs
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trigger_profiles_updated_at
    BEFORE UPDATE ON profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- Auto-create profile on signup
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO profiles (id, display_name)
    VALUES (
        NEW.id, 
        COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.raw_user_meta_data->>'name', 'User')
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION handle_new_user();

-- Generate slug from name
CREATE OR REPLACE FUNCTION generate_slug(input_text TEXT)
RETURNS TEXT AS $$
DECLARE
    slug TEXT;
    counter INTEGER := 0;
    base_slug TEXT;
BEGIN
    -- Normalize: lowercase, replace spaces with hyphens, remove special chars
    base_slug := LOWER(TRIM(input_text));
    base_slug := REGEXP_REPLACE(base_slug, '[^a-z0-9\s-]', '', 'g');
    base_slug := REGEXP_REPLACE(base_slug, '\s+', '-', 'g');
    base_slug := REGEXP_REPLACE(base_slug, '-+', '-', 'g');
    base_slug := TRIM(BOTH '-' FROM base_slug);
    
    slug := base_slug;
    
    -- Check uniqueness and add counter if needed
    WHILE EXISTS (SELECT 1 FROM fairs WHERE fairs.slug = slug) LOOP
        counter := counter + 1;
        slug := base_slug || '-' || counter;
    END LOOP;
    
    RETURN slug;
END;
$$ LANGUAGE plpgsql;

-- Generate fingerprint for deduplication
CREATE OR REPLACE FUNCTION generate_fair_fingerprint(
    fair_name TEXT,
    fair_city TEXT,
    fair_year INTEGER
) RETURNS TEXT AS $$
BEGIN
    RETURN LOWER(
        REGEXP_REPLACE(
            CONCAT(fair_name, '-', fair_city, '-', fair_year::TEXT),
            '[^a-z0-9]', '', 'g'
        )
    );
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- Update fair status based on dates
CREATE OR REPLACE FUNCTION update_fair_status()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.end_date < CURRENT_DATE AND NEW.status = 'active' THEN
        NEW.status := 'completed';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_fair_status_update
    BEFORE INSERT OR UPDATE ON fairs
    FOR EACH ROW EXECUTE FUNCTION update_fair_status();

-- ============================================
-- SEED DATA: Countries
-- ============================================

INSERT INTO countries (code, name_en, name_tr, continent) VALUES
('TR', 'Turkey', 'Turkiye', 'Europe'),
('DE', 'Germany', 'Almanya', 'Europe'),
('US', 'United States', 'Amerika Birlesik Devletleri', 'North America'),
('CN', 'China', 'Cin', 'Asia'),
('AE', 'United Arab Emirates', 'Birlesik Arap Emirlikleri', 'Asia'),
('IT', 'Italy', 'Italya', 'Europe'),
('FR', 'France', 'Fransa', 'Europe'),
('GB', 'United Kingdom', 'Birlesik Krallik', 'Europe'),
('ES', 'Spain', 'Ispanya', 'Europe'),
('NL', 'Netherlands', 'Hollanda', 'Europe'),
('JP', 'Japan', 'Japonya', 'Asia'),
('KR', 'South Korea', 'Guney Kore', 'Asia'),
('IN', 'India', 'Hindistan', 'Asia'),
('BR', 'Brazil', 'Brezilya', 'South America'),
('AU', 'Australia', 'Avustralya', 'Oceania'),
('RU', 'Russia', 'Rusya', 'Europe'),
('SA', 'Saudi Arabia', 'Suudi Arabistan', 'Asia'),
('SG', 'Singapore', 'Singapur', 'Asia'),
('HK', 'Hong Kong', 'Hong Kong', 'Asia'),
('CH', 'Switzerland', 'Isvicre', 'Europe')
ON CONFLICT (code) DO NOTHING;

-- ============================================
-- SEED DATA: Categories
-- ============================================

INSERT INTO categories (slug, name_en, name_tr, icon) VALUES
('technology', 'Technology', 'Teknoloji', 'cpu'),
('textile', 'Textile & Fashion', 'Tekstil & Moda', 'shirt'),
('food', 'Food & Beverage', 'Gida & Icecek', 'utensils'),
('automotive', 'Automotive', 'Otomotiv', 'car'),
('healthcare', 'Healthcare & Medical', 'Saglik & Medikal', 'heart-pulse'),
('construction', 'Construction & Building', 'Insaat & Yapi', 'building'),
('agriculture', 'Agriculture', 'Tarim', 'wheat'),
('energy', 'Energy & Environment', 'Enerji & Cevre', 'zap'),
('tourism', 'Tourism & Hospitality', 'Turizm & Konaklama', 'plane'),
('furniture', 'Furniture & Decor', 'Mobilya & Dekorasyon', 'sofa'),
('packaging', 'Packaging', 'Ambalaj', 'package'),
('machinery', 'Machinery & Equipment', 'Makine & Ekipman', 'cog'),
('beauty', 'Beauty & Cosmetics', 'Guzellik & Kozmetik', 'sparkles'),
('electronics', 'Electronics', 'Elektronik', 'smartphone'),
('logistics', 'Logistics & Transport', 'Lojistik & Ulasim', 'truck'),
('education', 'Education', 'Egitim', 'graduation-cap'),
('security', 'Security & Defense', 'Guvenlik & Savunma', 'shield'),
('jewelry', 'Jewelry & Watches', 'Mucevher & Saat', 'gem'),
('plastics', 'Plastics & Rubber', 'Plastik & Kaucuk', 'box'),
('printing', 'Printing & Publishing', 'Matbaa & Yayincilik', 'printer')
ON CONFLICT (slug) DO NOTHING;
