-- ============================================
-- SEED DATA: Fairs (Real dates and information)
-- ============================================

-- Get category IDs
DO $$
DECLARE
    cat_technology INT;
    cat_automotive INT;
    cat_healthcare INT;
    cat_construction INT;
    cat_energy INT;
    cat_food INT;
    cat_textile INT;
    cat_machinery INT;
    cat_security INT;
    cat_electronics INT;
BEGIN
    SELECT id INTO cat_technology FROM categories WHERE slug = 'technology';
    SELECT id INTO cat_automotive FROM categories WHERE slug = 'automotive';
    SELECT id INTO cat_healthcare FROM categories WHERE slug = 'healthcare';
    SELECT id INTO cat_construction FROM categories WHERE slug = 'construction';
    SELECT id INTO cat_energy FROM categories WHERE slug = 'energy';
    SELECT id INTO cat_food FROM categories WHERE slug = 'food';
    SELECT id INTO cat_textile FROM categories WHERE slug = 'textile';
    SELECT id INTO cat_machinery FROM categories WHERE slug = 'machinery';
    SELECT id INTO cat_security FROM categories WHERE slug = 'security';
    SELECT id INTO cat_electronics FROM categories WHERE slug = 'electronics';

    -- ============================================
    -- 2026 FAIRS
    -- ============================================

    -- Hannover Messe 2026 (Real dates: April 13-17, 2026)
    INSERT INTO fairs (
        slug, name, description, start_date, end_date, country_code, city,
        venue, website, category_id, is_featured, visitor_count, exhibitor_count,
        exhibition_area, frequency
    ) VALUES (
        'hannover-messe-2026',
        'Hannover Messe 2026',
        'Dünyanın en büyük endüstriyel teknoloji fuarı. Otomasyon, dijitalleşme, enerji çözümleri, lojistik ve mühendislik alanlarında son teknolojileri sergiler. 5.000''den fazla katılımcı ve 200.000''den fazla ziyaretçi ile sektörün buluşma noktası.',
        '2026-04-13', '2026-04-17', 'DE', 'Hannover',
        'Deutsche Messe AG', 'https://www.hannovermesse.de',
        cat_technology, TRUE, 200000, 5000, 250000, 'yearly'
    ) ON CONFLICT (slug) DO NOTHING;

    -- IFAT Munich 2026 (Real dates: May 4-8, 2026)
    INSERT INTO fairs (
        slug, name, description, start_date, end_date, country_code, city,
        venue, website, category_id, is_featured, visitor_count, exhibitor_count,
        exhibition_area, frequency
    ) VALUES (
        'ifat-munich-2026',
        'IFAT Munich 2026',
        'Su, atık su, atık ve hammadde yönetimi için dünyanın lider ticaret fuarı. Çevre teknolojileri, geri dönüşüm sistemleri ve sürdürülebilir çözümler sergilenir. 3.000+ katılımcı, 140.000+ ziyaretçi.',
        '2026-05-04', '2026-05-08', 'DE', 'Munich',
        'Messe München', 'https://www.ifat.de',
        cat_energy, TRUE, 140000, 3000, 260000, 'biennial'
    ) ON CONFLICT (slug) DO NOTHING;

    -- Automechanika Istanbul 2026 (Real dates: June 4-7, 2026)
    INSERT INTO fairs (
        slug, name, description, start_date, end_date, country_code, city,
        venue, website, category_id, is_featured, visitor_count, exhibitor_count,
        exhibition_area, frequency
    ) VALUES (
        'automechanika-istanbul-2026',
        'Automechanika Istanbul 2026',
        'Avrasya''nın en büyük otomotiv endüstrisi fuarı. Yedek parça, servis ekipmanları, aksesuarlar ve tuning ürünleri. Türkiye ve çevre ülkelerden alıcılarla buluşma fırsatı.',
        '2026-06-04', '2026-06-07', 'TR', 'Istanbul',
        'TÜYAP Fuar ve Kongre Merkezi', 'https://automechanika-istanbul.tr.messefrankfurt.com',
        cat_automotive, TRUE, 90000, 1400, 120000, 'yearly'
    ) ON CONFLICT (slug) DO NOTHING;

    -- IAA Transportation 2026 (Real dates: September 17-22, 2026)
    INSERT INTO fairs (
        slug, name, description, start_date, end_date, country_code, city,
        venue, website, category_id, is_featured, visitor_count, exhibitor_count,
        exhibition_area, frequency
    ) VALUES (
        'iaa-transportation-2026',
        'IAA Transportation 2026',
        'Ticari araçlar ve ulaşım için uluslararası fuar. Kamyonlar, otobüsler, treylerler, lojistik çözümler ve sürüş teknolojileri. Almanya''nın önde gelen otomotiv etkinliği.',
        '2026-09-17', '2026-09-22', 'DE', 'Hannover',
        'Deutsche Messe AG', 'https://www.iaa-transportation.com',
        cat_automotive, TRUE, 150000, 2000, 200000, 'biennial'
    ) ON CONFLICT (slug) DO NOTHING;

    -- MEDICA 2026 (Real dates: November 16-19, 2026)
    INSERT INTO fairs (
        slug, name, description, start_date, end_date, country_code, city,
        venue, website, category_id, is_featured, visitor_count, exhibitor_count,
        exhibition_area, frequency
    ) VALUES (
        'medica-2026',
        'MEDICA 2026',
        'Dünyanın en büyük tıbbi ticaret fuarı. Tıbbi cihazlar, laboratuvar ekipmanları, tanı sistemleri, IT çözümleri ve sağlık hizmetleri. 5.000+ katılımcı, 81.000+ ziyaretçi.',
        '2026-11-16', '2026-11-19', 'DE', 'Düsseldorf',
        'Messe Düsseldorf', 'https://www.medica-tradefair.com',
        cat_healthcare, TRUE, 81000, 5000, 120000, 'yearly'
    ) ON CONFLICT (slug) DO NOTHING;

    -- ============================================
    -- 2027 FAIRS
    -- ============================================

    -- CES 2027 (Real dates: January 5-8, 2027)
    INSERT INTO fairs (
        slug, name, description, start_date, end_date, country_code, city,
        venue, website, category_id, is_featured, visitor_count, exhibitor_count,
        exhibition_area, frequency
    ) VALUES (
        'ces-2027',
        'CES 2027',
        'Dünyanın en etkili teknoloji etkinliği. Tüketici elektroniği, yapay zeka, otonom araçlar, akıllı ev teknolojileri ve dijital sağlık. Geleceğin teknolojilerini ilk burada görün.',
        '2027-01-05', '2027-01-08', 'US', 'Las Vegas',
        'Las Vegas Convention Center', 'https://www.ces.tech',
        cat_electronics, TRUE, 180000, 4500, 280000, 'yearly'
    ) ON CONFLICT (slug) DO NOTHING;

    -- Texworld Paris 2027 (Real dates: February 8-10, 2027)
    INSERT INTO fairs (
        slug, name, description, start_date, end_date, country_code, city,
        venue, website, category_id, is_featured, visitor_count, exhibitor_count,
        exhibition_area, frequency
    ) VALUES (
        'texworld-paris-2027',
        'Texworld Paris 2027',
        'Uluslararası tekstil fuarı. Kumaşlar, aksesuarlar, lifler ve iplikler. Moda endüstrisinin profesyonelleri için küresel buluşma noktası. Sürdürülebilir tekstil çözümleri.',
        '2027-02-08', '2027-02-10', 'FR', 'Paris',
        'Paris Le Bourget', 'https://www.texworld-paris.fr.messefrankfurt.com',
        cat_textile, TRUE, 45000, 1800, 85000, 'biannual'
    ) ON CONFLICT (slug) DO NOTHING;

    -- IDEX 2027 (Real dates: February 22-26, 2027)
    INSERT INTO fairs (
        slug, name, description, start_date, end_date, country_code, city,
        venue, website, category_id, is_featured, visitor_count, exhibitor_count,
        exhibition_area, frequency
    ) VALUES (
        'idex-2027',
        'IDEX 2027',
        'Orta Doğu ve Kuzey Afrika''nın en büyük savunma ve güvenlik fuarı. Kara, deniz ve hava savunma sistemleri. 1.400+ katılımcı, 100.000+ ziyaretçi.',
        '2027-02-22', '2027-02-26', 'AE', 'Abu Dhabi',
        'ADNEC - Abu Dhabi National Exhibition Centre', 'https://www.idexuae.ae',
        cat_security, TRUE, 100000, 1400, 150000, 'biennial'
    ) ON CONFLICT (slug) DO NOTHING;

    -- Anuga 2027 (Real dates: October 9-13, 2027)
    INSERT INTO fairs (
        slug, name, description, start_date, end_date, country_code, city,
        venue, website, category_id, is_featured, visitor_count, exhibitor_count,
        exhibition_area, frequency
    ) VALUES (
        'anuga-2027',
        'Anuga 2027',
        'Gıda ve içecek sektörünün dünya lideri fuarı. 7.900+ katılımcı, 170.000+ ziyaretçi. Perakende, food service, teknoloji ve yenilikçi gıda çözümleri. 10 özel fuar tek çatı altında.',
        '2027-10-09', '2027-10-13', 'DE', 'Cologne',
        'Koelnmesse', 'https://www.anuga.com',
        cat_food, TRUE, 170000, 7900, 284000, 'biennial'
    ) ON CONFLICT (slug) DO NOTHING;

    -- ============================================
    -- 2028 FAIRS
    -- ============================================

    -- Bauma 2028 (Real dates: April 3-9, 2028)
    INSERT INTO fairs (
        slug, name, description, start_date, end_date, country_code, city,
        venue, website, category_id, is_featured, visitor_count, exhibitor_count,
        exhibition_area, frequency
    ) VALUES (
        'bauma-2028',
        'Bauma 2028',
        'Dünyanın en büyük inşaat makineleri, yapı malzemeleri ve madencilik ekipmanları fuarı. 614.000 ziyaretçi, 3.700+ katılımcı, 614.000 m² sergi alanı. Her 3 yılda bir düzenlenir.',
        '2028-04-03', '2028-04-09', 'DE', 'Munich',
        'Messe München', 'https://www.bauma.de',
        cat_construction, TRUE, 614000, 3700, 614000, 'triennial'
    ) ON CONFLICT (slug) DO NOTHING;

    -- ============================================
    -- ADDITIONAL FAIRS FOR MORE DATA
    -- ============================================

    -- Embedded World 2026 (March 10-12, 2026)
    INSERT INTO fairs (
        slug, name, description, start_date, end_date, country_code, city,
        venue, website, category_id, is_featured, visitor_count, exhibitor_count,
        exhibition_area, frequency
    ) VALUES (
        'embedded-world-2026',
        'Embedded World 2026',
        'Gömülü sistemler için dünyanın lider fuarı. Mikroişlemciler, yazılım, araçlar ve hizmetler. IoT, yapay zeka ve otomasyon teknolojileri.',
        '2026-03-10', '2026-03-12', 'DE', 'Nuremberg',
        'NürnbergMesse', 'https://www.embedded-world.de',
        cat_electronics, FALSE, 32000, 1100, 55000, 'yearly'
    ) ON CONFLICT (slug) DO NOTHING;

    -- Light + Building 2026 (March 8-13, 2026)
    INSERT INTO fairs (
        slug, name, description, start_date, end_date, country_code, city,
        venue, website, category_id, is_featured, visitor_count, exhibitor_count,
        exhibition_area, frequency
    ) VALUES (
        'light-building-2026',
        'Light + Building 2026',
        'Aydınlatma ve bina hizmetleri teknolojisi için dünyanın lider fuarı. Akıllı bina çözümleri, LED teknolojileri ve elektrik mühendisliği.',
        '2026-03-08', '2026-03-13', 'DE', 'Frankfurt',
        'Messe Frankfurt', 'https://www.light-building.messefrankfurt.com',
        cat_construction, FALSE, 220000, 2700, 270000, 'biennial'
    ) ON CONFLICT (slug) DO NOTHING;

    -- Interpack 2026 (May 7-13, 2026)
    INSERT INTO fairs (
        slug, name, description, start_date, end_date, country_code, city,
        venue, website, category_id, is_featured, visitor_count, exhibitor_count,
        exhibition_area, frequency
    ) VALUES (
        'interpack-2026',
        'Interpack 2026',
        'Ambalaj ve ilgili süreç endüstrisi için dünyanın lider fuarı. Paketleme makineleri, malzemeler ve sürdürülebilir ambalaj çözümleri.',
        '2026-05-07', '2026-05-13', 'DE', 'Düsseldorf',
        'Messe Düsseldorf', 'https://www.interpack.com',
        cat_machinery, FALSE, 170000, 2700, 177000, 'triennial'
    ) ON CONFLICT (slug) DO NOTHING;

    -- WIN Eurasia 2026 (March 4-7, 2026)
    INSERT INTO fairs (
        slug, name, description, start_date, end_date, country_code, city,
        venue, website, category_id, is_featured, visitor_count, exhibitor_count,
        exhibition_area, frequency
    ) VALUES (
        'win-eurasia-2026',
        'WIN Eurasia 2026',
        'Türkiye''nin en büyük sanayi fuarı. Otomasyon, metal işleme, kaynak teknolojileri ve yüzey işlem. Avrasya''nın üretim merkezi.',
        '2026-03-04', '2026-03-07', 'TR', 'Istanbul',
        'TÜYAP Fuar ve Kongre Merkezi', 'https://www.win-eurasia.com',
        cat_machinery, FALSE, 65000, 1200, 120000, 'yearly'
    ) ON CONFLICT (slug) DO NOTHING;

    -- Motek 2026 (October 5-8, 2026)
    INSERT INTO fairs (
        slug, name, description, start_date, end_date, country_code, city,
        venue, website, category_id, is_featured, visitor_count, exhibitor_count,
        exhibition_area, frequency
    ) VALUES (
        'motek-2026',
        'Motek 2026',
        'Üretim ve montaj otomasyonu için uluslararası fuar. Robotik, handling sistemleri ve endüstriyel görüntü işleme.',
        '2026-10-05', '2026-10-08', 'DE', 'Stuttgart',
        'Messe Stuttgart', 'https://www.motek-messe.de',
        cat_technology, FALSE, 35000, 900, 65000, 'yearly'
    ) ON CONFLICT (slug) DO NOTHING;

END $$;

-- Create fair_categories relations (many-to-many)
-- This associates fairs with multiple categories for better searchability
INSERT INTO fair_categories (fair_id, category_id)
SELECT f.id, c.id FROM fairs f, categories c
WHERE f.slug = 'hannover-messe-2026' AND c.slug IN ('technology', 'machinery', 'energy', 'electronics')
ON CONFLICT DO NOTHING;

INSERT INTO fair_categories (fair_id, category_id)
SELECT f.id, c.id FROM fairs f, categories c
WHERE f.slug = 'ces-2027' AND c.slug IN ('technology', 'electronics', 'automotive')
ON CONFLICT DO NOTHING;

INSERT INTO fair_categories (fair_id, category_id)
SELECT f.id, c.id FROM fairs f, categories c
WHERE f.slug = 'bauma-2028' AND c.slug IN ('construction', 'machinery')
ON CONFLICT DO NOTHING;
