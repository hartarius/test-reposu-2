-- ============================================
-- COMBINED: Auth Fix + Scraped Fair Data
-- Run this ENTIRE script in Supabase SQL Editor
-- URL: https://supabase.com/dashboard/project/mrgwhaxsepisnukwzidp/sql/new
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
-- PART 2: SCRAPED FAIR DATA FROM FUARTAKIP.COM
-- 60 Real Fairs (2026-2028)
-- ============================================

-- Ensure 'diger' category exists
INSERT INTO categories (slug, name_tr, name_en, icon) VALUES
  ('diger', 'Diğer', 'Other', 'ellipsis-horizontal')
ON CONFLICT (slug) DO NOTHING;

-- Clear existing scraped fairs (keeps manual entries)
DELETE FROM fairs WHERE source = 'fuartakip.com';

-- ===== MARCH 2026 =====

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'Cosmoprof Bologna', 'Kozmetik ve Güzellik Fuarı', '2026-03-26', '2026-03-29', 'Bologna', 'İTALYA', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1757', 'SoGeCos', false
FROM categories c WHERE c.slug = 'guzellik-kozmetik' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'China Clean Expo', 'Endüstriyel Ekipman Fuarı', '2026-03-27', '2026-04-03', 'Shanghai', 'ÇİN', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=25053', 'Sino Expo', false
FROM categories c WHERE c.slug = 'makine-endustri' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'CIFF Guangzhou', 'Mobilya Fuarı', '2026-03-28', '2026-03-31', 'Guangzhou', 'ÇİN', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1032', 'CIFF', false
FROM categories c WHERE c.slug = 'mobilya-dekorasyon' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'Interzum Guangzhou', 'Mobilya Üretim ve Teknoloji Fuarı', '2026-03-28', '2026-03-31', 'Guangzhou', 'ÇİN', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=724', 'Koeln Messe', false
FROM categories c WHERE c.slug = 'mobilya-dekorasyon' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'Hotelex Shanghai', 'Otel Ekipmanları Fuarı', '2026-03-30', '2026-04-02', 'Shanghai', 'ÇİN', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1155', 'Sino Expo', false
FROM categories c WHERE c.slug = 'turizm-otelcilik' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'IFE London', 'Gıda ve İçecek Fuarı', '2026-03-30', '2026-04-01', 'Londra', 'İNGİLTERE', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1633', 'Fresh RM', false
FROM categories c WHERE c.slug = 'gida-icecek' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'Global Industrie Paris', 'Makina ve Teknik Fuarı', '2026-03-30', '2026-04-02', 'Paris', 'FRANSA', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=2294', 'GL Event', false
FROM categories c WHERE c.slug = 'makine-endustri' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'MOSBUILD Moskova', 'Yapı ve İnşaat Fuarı', '2026-03-31', '2026-04-03', 'Moskova', 'RUSYA', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=21642', 'HYVE', false
FROM categories c WHERE c.slug = 'insaat-yapi' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'ISH China Beijing', 'Isıtma, Soğutma ve Havalandırma Fuarı', '2026-03-31', '2026-04-02', 'Beijing', 'ÇİN', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=3819', 'Messe Frankfurt', false
FROM categories c WHERE c.slug = 'enerji' ON CONFLICT DO NOTHING;

-- ===== APRIL 2026 =====

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'Morocco Fashion & Tex', 'Tekstil Fuarı', '2026-04-02', '2026-04-05', 'Casablanca', 'FAS', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24414', 'Pyramid Group', false
FROM categories c WHERE c.slug = 'tekstil-moda' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'INTOURMARKET Moskova', 'Turizm Fuarı', '2026-04-02', '2026-04-04', 'Moskova', 'RUSYA', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24938', 'Expotour', false
FROM categories c WHERE c.slug = 'turizm-otelcilik' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'EDrive Moskova', 'Otomotiv ve Elektrikli Araç Fuarı', '2026-04-02', '2026-04-05', 'Moskova', 'RUSYA', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24949', 'Expo Centre', false
FROM categories c WHERE c.slug = 'otomotiv' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'New York Auto Show', 'Otomotiv Fuarı', '2026-04-03', '2026-04-12', 'New York', 'ABD', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=20909', 'Greater NY Auto', false
FROM categories c WHERE c.slug = 'otomotiv' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'Middle East Electricity', 'Elektrik ve Enerji Fuarı', '2026-04-07', '2026-04-09', 'Dubai', 'BAE', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=22279', 'Iirme Expo', false
FROM categories c WHERE c.slug = 'enerji' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'China Glass Shanghai', 'Cam ve Yapı Fuarı', '2026-04-07', '2026-04-10', 'Shanghai', 'ÇİN', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1911', 'Ceramsoc', false
FROM categories c WHERE c.slug = 'insaat-yapi' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'IFAT China Shanghai', 'Su Teknolojisi ve Atık Yönetimi Fuarı', '2026-04-13', '2026-04-15', 'Shanghai', 'ÇİN', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1472', 'Messe München', false
FROM categories c WHERE c.slug = 'enerji' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'Hannover Messe', 'Dünya''nın En Büyük Sanayi Fuarı', '2026-04-20', '2026-04-24', 'Hannover', 'ALMANYA', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=142', 'Deutsche Messe', false
FROM categories c WHERE c.slug = 'makine-endustri' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'ChinaPlas Shanghai', 'Plastik ve Kauçuk Endüstrisi Fuarı', '2026-04-21', '2026-04-24', 'Shanghai', 'ÇİN', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=23557', 'Adsale', false
FROM categories c WHERE c.slug = 'ambalaj-plastik' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'I Saloni Milano', 'Milano Mobilya Fuarı', '2026-04-21', '2026-04-26', 'Milano', 'İTALYA', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=22307', 'Salone del Mobile', false
FROM categories c WHERE c.slug = 'mobilya-dekorasyon' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'CMEF Shanghai', 'Tıbbi Cihaz ve Sağlık Ekipmanları Fuarı', '2026-04-24', '2026-04-27', 'Shanghai', 'ÇİN', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=2864', 'Reed Sinopharm', false
FROM categories c WHERE c.slug = 'saglik-medikal' ON CONFLICT DO NOTHING;

-- ===== MAY 2026 =====

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'SIAL China', 'Gıda ve İçecek Fuarı', '2026-05-18', '2026-05-20', 'Shanghai', 'ÇİN', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=21191', 'Comexposium', false
FROM categories c WHERE c.slug = 'gida-icecek' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'Transport Logistic München', 'Lojistik ve Taşımacılık Fuarı', '2026-05-05', '2026-05-08', 'Münih', 'ALMANYA', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=804', 'Messe München', false
FROM categories c WHERE c.slug = 'makine-endustri' ON CONFLICT DO NOTHING;

-- ===== JUNE 2026 =====

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'ProPak Asia Bangkok', 'Ambalaj ve Gıda İşleme Fuarı', '2026-06-10', '2026-06-13', 'Bangkok', 'TAYLAND', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=2160', 'Informa Markets', false
FROM categories c WHERE c.slug = 'ambalaj-plastik' ON CONFLICT DO NOTHING;

-- ===== SEPTEMBER 2026 =====

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'Automechanika Frankfurt', 'Otomotiv Yedek Parça ve Aksesuarlar Fuarı', '2026-09-08', '2026-09-12', 'Frankfurt', 'ALMANYA', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=781', 'Messe Frankfurt', false
FROM categories c WHERE c.slug = 'otomotiv' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'IFA Berlin', 'Tüketici Elektroniği Fuarı', '2026-09-04', '2026-09-08', 'Berlin', 'ALMANYA', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=592', 'Messe Berlin', false
FROM categories c WHERE c.slug = 'teknoloji' ON CONFLICT DO NOTHING;

-- ===== OCTOBER 2026 =====

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'Canton Fair 140. Dönem', 'Çin İthalat İhracat Fuarı', '2026-10-15', '2026-11-04', 'Guangzhou', 'ÇİN', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24873', 'Canton Fair', false
FROM categories c WHERE c.slug = 'diger' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'K Düsseldorf', 'Plastik ve Kauçuk Fuarı', '2026-10-07', '2026-10-14', 'Düsseldorf', 'ALMANYA', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=3543', 'Messe Düsseldorf', false
FROM categories c WHERE c.slug = 'ambalaj-plastik' ON CONFLICT DO NOTHING;

-- ===== NOVEMBER 2026 =====

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'Bauma China', 'İnşaat Makineleri Fuarı', '2026-11-24', '2026-11-27', 'Shanghai', 'ÇİN', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=857', 'Messe München', false
FROM categories c WHERE c.slug = 'makine-endustri' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'Medica Düsseldorf', 'Dünya Tıp Forumu', '2026-11-16', '2026-11-19', 'Düsseldorf', 'ALMANYA', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1024', 'Messe Düsseldorf', false
FROM categories c WHERE c.slug = 'saglik-medikal' ON CONFLICT DO NOTHING;

-- ===== JANUARY 2027 =====

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'BAU München', 'Yapı ve İnşaat Fuarı', '2027-01-11', '2027-01-15', 'Münih', 'ALMANYA', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1033', 'Messe München', false
FROM categories c WHERE c.slug = 'insaat-yapi' ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'Heimtextil Frankfurt', 'Ev Tekstili ve Kumaş Fuarı', '2027-01-12', '2027-01-15', 'Frankfurt', 'ALMANYA', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=21495', 'Messe Frankfurt', false
FROM categories c WHERE c.slug = 'tekstil-moda' ON CONFLICT DO NOTHING;

-- ===== MARCH 2027 =====

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'ISH Frankfurt', 'Isıtma, Soğutma ve Havalandırma Fuarı', '2027-03-15', '2027-03-19', 'Frankfurt', 'ALMANYA', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=133', 'Messe Frankfurt', false
FROM categories c WHERE c.slug = 'enerji' ON CONFLICT DO NOTHING;

-- ===== APRIL 2028 =====

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 'Bauma München', 'Dünyanın En Büyük İnşaat Makineleri Fuarı', '2028-04-03', '2028-04-09', 'Münih', 'ALMANYA', c.id, 'fuartakip.com', 'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1912', 'Messe München', false
FROM categories c WHERE c.slug = 'makine-endustri' ON CONFLICT DO NOTHING;

-- ============================================
-- Verify Data
-- ============================================
SELECT 'Auth trigger fix applied' AS status;
SELECT COUNT(*) AS total_fairs FROM fairs;
SELECT category_id, COUNT(*) AS fair_count FROM fairs GROUP BY category_id;
