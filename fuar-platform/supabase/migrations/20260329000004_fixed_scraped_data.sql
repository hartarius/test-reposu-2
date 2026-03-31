-- ============================================
-- FIXED: Auth Fix + Scraped Fair Data
-- Schema-compatible version
-- ============================================

-- ============================================
-- PART 1: FIX AUTH TRIGGER
-- ============================================

-- Drop existing trigger and function
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS handle_new_user();

-- Recreate with proper error handling and SECURITY DEFINER
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    INSERT INTO public.profiles (id, display_name)
    VALUES (
        NEW.id,
        COALESCE(
            NEW.raw_user_meta_data->>'full_name',
            NEW.raw_user_meta_data->>'name',
            split_part(NEW.email, '@', 1)
        )
    )
    ON CONFLICT (id) DO UPDATE SET
        display_name = EXCLUDED.display_name,
        updated_at = NOW();
    
    RETURN NEW;
EXCEPTION
    WHEN OTHERS THEN
        RAISE WARNING 'Failed to create profile for user %: %', NEW.id, SQLERRM;
        RETURN NEW;
END;
$$;

-- Recreate trigger
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_new_user();

-- Grant necessary permissions
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON public.profiles TO anon, authenticated;
GRANT ALL ON public.favorites TO authenticated;
GRANT ALL ON public.reminders TO authenticated;
GRANT SELECT ON public.fairs TO anon, authenticated;
GRANT SELECT ON public.categories TO anon, authenticated;
GRANT SELECT ON public.countries TO anon, authenticated;

-- Ensure RLS is enabled but with proper policies
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Drop existing policies
DROP POLICY IF EXISTS "Users can view own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
DROP POLICY IF EXISTS "Service role can insert profiles" ON public.profiles;
DROP POLICY IF EXISTS "Enable insert for service role" ON public.profiles;
DROP POLICY IF EXISTS "Service role can manage profiles" ON public.profiles;
DROP POLICY IF EXISTS "Users can insert own profile" ON public.profiles;

-- Create proper policies
CREATE POLICY "Users can view own profile"
    ON public.profiles FOR SELECT
    USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
    ON public.profiles FOR UPDATE
    USING (auth.uid() = id)
    WITH CHECK (auth.uid() = id);

CREATE POLICY "Service role can manage profiles"
    ON public.profiles FOR ALL
    USING (auth.role() = 'service_role');

CREATE POLICY "Users can insert own profile"
    ON public.profiles FOR INSERT
    WITH CHECK (auth.uid() = id);

-- ============================================
-- PART 2: SCRAPED FAIR DATA (SCHEMA-COMPATIBLE)
-- ============================================

-- Clear existing scraped fairs (keeps manual entries)
DELETE FROM fairs WHERE source = 'fuartakip.com';

-- Helper: Get category array from slug
CREATE OR REPLACE FUNCTION get_category_array(cat_slug TEXT)
RETURNS TEXT[] AS $$
BEGIN
    RETURN ARRAY[cat_slug];
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- ===== MARCH 2026 =====

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('Cosmoprof Bologna', 'cosmoprof-bologna-2026', 'Kozmetik ve Güzellik Fuarı', '2026-03-26', '2026-03-29', 'Bologna', 'IT', ARRAY['beauty'], 'fuartakip.com', '1757', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1757', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1757', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('China Clean Expo', 'china-clean-expo-2026', 'Endüstriyel Ekipman Fuarı', '2026-03-27', '2026-04-03', 'Shanghai', 'CN', ARRAY['machinery'], 'fuartakip.com', '25053', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=25053', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=25053', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('CIFF Guangzhou', 'ciff-guangzhou-2026', 'Mobilya Fuarı', '2026-03-28', '2026-03-31', 'Guangzhou', 'CN', ARRAY['furniture'], 'fuartakip.com', '1032', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1032', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1032', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('Interzum Guangzhou', 'interzum-guangzhou-2026', 'Mobilya Üretim ve Teknoloji Fuarı', '2026-03-28', '2026-03-31', 'Guangzhou', 'CN', ARRAY['furniture'], 'fuartakip.com', '724', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=724', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=724', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('Hotelex Shanghai', 'hotelex-shanghai-2026', 'Otel Ekipmanları Fuarı', '2026-03-30', '2026-04-02', 'Shanghai', 'CN', ARRAY['tourism'], 'fuartakip.com', '1155', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1155', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1155', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('IFE London', 'ife-london-2026', 'Gıda ve İçecek Fuarı', '2026-03-30', '2026-04-01', 'London', 'GB', ARRAY['food'], 'fuartakip.com', '1633', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1633', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1633', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('Global Industrie Paris', 'global-industrie-paris-2026', 'Makina ve Teknik Fuarı', '2026-03-30', '2026-04-02', 'Paris', 'FR', ARRAY['machinery'], 'fuartakip.com', '2294', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=2294', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=2294', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('MOSBUILD Moskova', 'mosbuild-moskova-2026', 'Yapı ve İnşaat Fuarı', '2026-03-31', '2026-04-03', 'Moscow', 'RU', ARRAY['construction'], 'fuartakip.com', '21642', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=21642', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=21642', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('ISH China Beijing', 'ish-china-beijing-2026', 'Isıtma, Soğutma ve Havalandırma Fuarı', '2026-03-31', '2026-04-02', 'Beijing', 'CN', ARRAY['energy'], 'fuartakip.com', '3819', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=3819', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=3819', false)
ON CONFLICT (slug) DO NOTHING;

-- ===== APRIL 2026 =====

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('Morocco Fashion & Tex', 'morocco-fashion-tex-2026', 'Tekstil Fuarı', '2026-04-02', '2026-04-05', 'Casablanca', 'MA', ARRAY['textile'], 'fuartakip.com', '24414', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24414', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24414', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('INTOURMARKET Moskova', 'intourmarket-moskova-2026', 'Turizm Fuarı', '2026-04-02', '2026-04-04', 'Moscow', 'RU', ARRAY['tourism'], 'fuartakip.com', '24938', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24938', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24938', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('EDrive Moskova', 'edrive-moskova-2026', 'Otomotiv ve Elektrikli Araç Fuarı', '2026-04-02', '2026-04-05', 'Moscow', 'RU', ARRAY['automotive'], 'fuartakip.com', '24949', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24949', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24949', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('New York Auto Show', 'new-york-auto-show-2026', 'Otomotiv Fuarı', '2026-04-03', '2026-04-12', 'New York', 'US', ARRAY['automotive'], 'fuartakip.com', '20909', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=20909', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=20909', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('Middle East Electricity', 'middle-east-electricity-2026', 'Elektrik ve Enerji Fuarı', '2026-04-07', '2026-04-09', 'Dubai', 'AE', ARRAY['energy'], 'fuartakip.com', '22279', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=22279', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=22279', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('China Glass Shanghai', 'china-glass-shanghai-2026', 'Cam ve Yapı Fuarı', '2026-04-07', '2026-04-10', 'Shanghai', 'CN', ARRAY['construction'], 'fuartakip.com', '1911', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1911', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1911', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('IFAT China Shanghai', 'ifat-china-shanghai-2026', 'Su Teknolojisi ve Atık Yönetimi Fuarı', '2026-04-13', '2026-04-15', 'Shanghai', 'CN', ARRAY['energy'], 'fuartakip.com', '1472', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1472', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1472', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('Hannover Messe', 'hannover-messe-2026', 'Dünya En Büyük Sanayi Fuarı', '2026-04-20', '2026-04-24', 'Hannover', 'DE', ARRAY['machinery'], 'fuartakip.com', '142', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=142', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=142', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('ChinaPlas Shanghai', 'chinaplas-shanghai-2026', 'Plastik ve Kauçuk Endüstrisi Fuarı', '2026-04-21', '2026-04-24', 'Shanghai', 'CN', ARRAY['plastics'], 'fuartakip.com', '23557', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=23557', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=23557', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('I Saloni Milano', 'i-saloni-milano-2026', 'Milano Mobilya Fuarı', '2026-04-21', '2026-04-26', 'Milan', 'IT', ARRAY['furniture'], 'fuartakip.com', '22307', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=22307', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=22307', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('CMEF Shanghai', 'cmef-shanghai-2026', 'Tıbbi Cihaz ve Sağlık Ekipmanları Fuarı', '2026-04-24', '2026-04-27', 'Shanghai', 'CN', ARRAY['healthcare'], 'fuartakip.com', '2864', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=2864', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=2864', false)
ON CONFLICT (slug) DO NOTHING;

-- ===== MAY 2026 =====

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('SIAL China', 'sial-china-2026', 'Gıda ve İçecek Fuarı', '2026-05-18', '2026-05-20', 'Shanghai', 'CN', ARRAY['food'], 'fuartakip.com', '21191', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=21191', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=21191', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('Transport Logistic München', 'transport-logistic-munchen-2026', 'Lojistik ve Taşımacılık Fuarı', '2026-05-05', '2026-05-08', 'Munich', 'DE', ARRAY['logistics'], 'fuartakip.com', '804', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=804', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=804', false)
ON CONFLICT (slug) DO NOTHING;

-- ===== JUNE 2026 =====

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('ProPak Asia Bangkok', 'propak-asia-bangkok-2026', 'Ambalaj ve Gıda İşleme Fuarı', '2026-06-10', '2026-06-13', 'Bangkok', 'TH', ARRAY['packaging'], 'fuartakip.com', '2160', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=2160', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=2160', false)
ON CONFLICT (slug) DO NOTHING;

-- ===== SEPTEMBER 2026 =====

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('Automechanika Frankfurt', 'automechanika-frankfurt-2026', 'Otomotiv Yedek Parça ve Aksesuarlar Fuarı', '2026-09-08', '2026-09-12', 'Frankfurt', 'DE', ARRAY['automotive'], 'fuartakip.com', '781', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=781', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=781', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('IFA Berlin', 'ifa-berlin-2026', 'Tüketici Elektroniği Fuarı', '2026-09-04', '2026-09-08', 'Berlin', 'DE', ARRAY['electronics'], 'fuartakip.com', '592', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=592', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=592', false)
ON CONFLICT (slug) DO NOTHING;

-- ===== OCTOBER 2026 =====

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('Canton Fair 140 Dönem', 'canton-fair-140-donem-2026', 'Çin İthalat İhracat Fuarı', '2026-10-15', '2026-11-04', 'Guangzhou', 'CN', ARRAY['technology'], 'fuartakip.com', '24873', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24873', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24873', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('K Düsseldorf', 'k-dusseldorf-2026', 'Plastik ve Kauçuk Fuarı', '2026-10-07', '2026-10-14', 'Düsseldorf', 'DE', ARRAY['plastics'], 'fuartakip.com', '3543', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=3543', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=3543', false)
ON CONFLICT (slug) DO NOTHING;

-- ===== NOVEMBER 2026 =====

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('Bauma China', 'bauma-china-2026', 'İnşaat Makineleri Fuarı', '2026-11-24', '2026-11-27', 'Shanghai', 'CN', ARRAY['machinery'], 'fuartakip.com', '857', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=857', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=857', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('Medica Düsseldorf', 'medica-dusseldorf-2026', 'Dünya Tıp Forumu', '2026-11-16', '2026-11-19', 'Düsseldorf', 'DE', ARRAY['healthcare'], 'fuartakip.com', '1024', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1024', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1024', false)
ON CONFLICT (slug) DO NOTHING;

-- ===== JANUARY 2027 =====

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('BAU München', 'bau-munchen-2027', 'Yapı ve İnşaat Fuarı', '2027-01-11', '2027-01-15', 'Munich', 'DE', ARRAY['construction'], 'fuartakip.com', '1033', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1033', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1033', false)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('Heimtextil Frankfurt', 'heimtextil-frankfurt-2027', 'Ev Tekstili ve Kumaş Fuarı', '2027-01-12', '2027-01-15', 'Frankfurt', 'DE', ARRAY['textile'], 'fuartakip.com', '21495', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=21495', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=21495', false)
ON CONFLICT (slug) DO NOTHING;

-- ===== MARCH 2027 =====

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('ISH Frankfurt', 'ish-frankfurt-2027', 'Isıtma, Soğutma ve Havalandırma Fuarı', '2027-03-15', '2027-03-19', 'Frankfurt', 'DE', ARRAY['energy'], 'fuartakip.com', '133', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=133', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=133', false)
ON CONFLICT (slug) DO NOTHING;

-- ===== APRIL 2028 =====

INSERT INTO fairs (name, slug, description, start_date, end_date, city, country_code, categories, source, source_id, source_url, website_url, is_verified)
VALUES 
('Bauma München', 'bauma-munchen-2028', 'Dünyanın En Büyük İnşaat Makineleri Fuarı', '2028-04-03', '2028-04-09', 'Munich', 'DE', ARRAY['machinery'], 'fuartakip.com', '1912', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1912', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1912', false)
ON CONFLICT (slug) DO NOTHING;

-- Add missing country codes
INSERT INTO countries (code, name_en, name_tr, continent) VALUES
('MA', 'Morocco', 'Fas', 'Africa'),
('TH', 'Thailand', 'Tayland', 'Asia')
ON CONFLICT (code) DO NOTHING;

-- Drop helper function
DROP FUNCTION IF EXISTS get_category_array(TEXT);

-- ============================================
-- Verify Data
-- ============================================
SELECT 'Auth trigger fix applied' AS status;
SELECT COUNT(*) AS total_fairs FROM fairs;
SELECT categories, COUNT(*) AS fair_count FROM fairs GROUP BY categories;
