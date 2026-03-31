-- Auto-generated fuar data from fuartakip.com
-- Generated: 2026-03-29T23:05:55.213818
-- Total fairs: 60

-- Ensure 'diger' category exists
INSERT INTO categories (slug, name_tr, name_en, icon, color) VALUES
  ('diger', 'Diğer', 'Other', 'ellipsis-horizontal', '#6B7280')
ON CONFLICT (slug) DO NOTHING;

-- Clear existing scraped fairs
DELETE FROM fairs WHERE source = 'fuartakip.com';

-- Insert fairs

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Cosmoprof Kozmetik',
  'Kozmetik',
  '2026-03-26',
  '2026-03-29',
  'BOLOGNA',
  'ITALYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1757',
  'SoGeCos',
  false
FROM categories c WHERE c.slug = 'guzellik-kozmetik'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'China Clean Expo Endüstriyel Ekipman',
  'Endüstriyel Ekipman',
  '2026-03-27',
  '2026-04-03',
  'Shanghai',
  'ÇİN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=25053',
  'Sino Expo',
  false
FROM categories c WHERE c.slug = 'makine-endustri'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'CIFF - Office Furniture Mobilya',
  'Mobilya',
  '2026-03-28',
  '2026-03-31',
  'Guangzhou',
  'ÇIN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1032',
  'CIFF',
  false
FROM categories c WHERE c.slug = 'mobilya-dekorasyon'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Interzum Guangzhou Mobilya Dekorasyon',
  'Mobilya Dekorasyon',
  '2026-03-28',
  '2026-03-31',
  'Guangzhou',
  'ÇIN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=724',
  'Koeln Messe',
  false
FROM categories c WHERE c.slug = 'mobilya-dekorasyon'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Hotelex Shanghai Endüstriyel Ekipman',
  'Endüstriyel Ekipman',
  '2026-03-30',
  '2026-04-02',
  'Shanghai',
  'ÇIN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1155',
  'Sino Expo',
  false
FROM categories c WHERE c.slug = 'makine-endustri'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'IFE Gıda',
  'Gıda',
  '2026-03-30',
  '2026-04-01',
  'Londra',
  'INGILTERE',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1633',
  'Fresh RM',
  false
FROM categories c WHERE c.slug = 'gida-icecek'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Global Industrie Makina ve Teknik',
  'Makina ve Teknik',
  '2026-03-30',
  '2026-04-02',
  'Paris',
  'FRANSA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=2294',
  'GL Event',
  false
FROM categories c WHERE c.slug = 'diger'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'MOSBUILD Yapı İnşaat',
  'Yapı İnşaat',
  '2026-03-31',
  '2026-04-03',
  'Moskova',
  'RUSYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=21642',
  'HYVE',
  false
FROM categories c WHERE c.slug = 'insaat-yapi'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Paper One Show Kagıt, Matbaa ve Etiket fuarı Abu',
  'Kagıt, Matbaa ve Etiket',
  '2026-03-31',
  '2026-04-02',
  'Dhabi',
  'BAE',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24897',
  'Al Furat Fuarcılık',
  false
FROM categories c WHERE c.slug = 'diger'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'SITL Logistics Solutions Lojistik Depolama',
  'Lojistik Depolama',
  '2026-03-31',
  '2026-04-02',
  'Paris',
  'FRANSA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=21598',
  'JEC Composites',
  false
FROM categories c WHERE c.slug = 'diger'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'ISH China & CIHE Enerji Isı ve Havalandırma',
  'Enerji Isı ve Havalandırma',
  '2026-03-31',
  '2026-04-02',
  'Beijing',
  'ÇIN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=3819',
  'Messe Frankfurt',
  false
FROM categories c WHERE c.slug = 'enerji'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'PHOTONICS Medika',
  'Medika',
  '2026-03-31',
  '2026-04-02',
  'Moskova',
  'RUSYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24945',
  'Expo Centre',
  false
FROM categories c WHERE c.slug = 'diger'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Morocco Home Expo Ev Tekstili',
  'Ev Tekstili',
  '2026-04-02',
  '2026-04-05',
  'OFEC',
  'FAS',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=23042',
  'Pyramids Group',
  false
FROM categories c WHERE c.slug = 'tekstil-moda'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Morocco Fashion & Tex Tekstil fuarı Casablanca',
  'Tekstil',
  '2026-04-02',
  '2026-04-05',
  'Fas',
  '',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24414',
  'Pyramid Group Fairs',
  false
FROM categories c WHERE c.slug = 'tekstil-moda'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'INTOURMARKET Turizm',
  'Turizm',
  '2026-04-02',
  '2026-04-04',
  'Moskova',
  'RUSYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24938',
  'Expotour Ltd',
  false
FROM categories c WHERE c.slug = 'turizm-otelcilik'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'EDrive 2026 Otomotiv ve Yan Sanayii',
  'Otomotiv ve Yan Sanayii',
  '2026-04-02',
  '2026-04-05',
  'Moskova',
  'RUSYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24949',
  'Expo Centre',
  false
FROM categories c WHERE c.slug = 'otomotiv'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'New York Auto Show Otomotiv ve Yan Sanayii fuarı New',
  'Otomotiv ve Yan Sanayii',
  '2026-04-03',
  '2026-04-12',
  'York',
  'ABD',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=20909',
  'Greater',
  false
FROM categories c WHERE c.slug = 'otomotiv'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'GET Show Guangzhou Elektrik Elektronik',
  'Elektrik Elektronik',
  '2026-04-06',
  '2026-04-08',
  'Guanzghou',
  'ÇİN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24771',
  'SCEE',
  false
FROM categories c WHERE c.slug = 'teknoloji'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Middle East Electricity Elektrik Elektronik',
  'Elektrik Elektronik',
  '2026-04-07',
  '2026-04-09',
  'Dubai',
  'BAE',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=22279',
  'Iirme Expo',
  false
FROM categories c WHERE c.slug = 'teknoloji'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'China Glass Yapı İnşaat',
  'Yapı İnşaat',
  '2026-04-07',
  '2026-04-10',
  'Shanghai',
  'ÇIN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1911',
  'Ceramsoc',
  false
FROM categories c WHERE c.slug = 'insaat-yapi'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Anuga Select Brazil Gıda fuarı Sao',
  'Gıda',
  '2026-04-07',
  '2026-04-09',
  'Paulo',
  'BREZİLYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24959',
  'Köln Messe',
  false
FROM categories c WHERE c.slug = 'gida-icecek'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Igatex Pakistan Tekstil Makinaları',
  'Tekstil Makinaları',
  '2026-04-08',
  '2026-04-11',
  'Karachi',
  'PAKISTAN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1024',
  'CEMS',
  false
FROM categories c WHERE c.slug = 'tekstil-moda'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'CRH Shanghai Enerji Isı ve Havalandırma',
  'Enerji Isı ve Havalandırma',
  '2026-04-08',
  '2026-04-10',
  'Shanghai',
  'ÇİN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24576',
  'BIEC',
  false
FROM categories c WHERE c.slug = 'enerji'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'China Refrigeration / CR Expo Enerji Isı ve Havalandırma',
  'Enerji Isı ve Havalandırma',
  '2026-04-08',
  '2026-04-10',
  'Shanghai',
  'ÇIN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=2277',
  'CCPIT',
  false
FROM categories c WHERE c.slug = 'enerji'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Automechanika Buenos Aires Otomotiv ve Yan Sanayii fuarı Buenos',
  'Otomotiv ve Yan Sanayii',
  '2026-04-08',
  '2026-04-11',
  'Aires',
  'ARJANTIN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=22267',
  'Messe Frankfurt',
  false
FROM categories c WHERE c.slug = 'otomotiv'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Gartex Texprocess Tekstil',
  'Tekstil',
  '2026-04-09',
  '2026-04-11',
  'Mumbai',
  'HİNDİSTAN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24978',
  'MEX Exhibitions',
  false
FROM categories c WHERE c.slug = 'tekstil-moda'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'CMEF Medika',
  'Medika',
  '2026-04-09',
  '2026-04-12',
  'Shanghai',
  'ÇIN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=22217',
  'Reed Sinopharm',
  false
FROM categories c WHERE c.slug = 'diger'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'WIRE & TUBE Dusseldorf Demir Çelik',
  'Demir Çelik',
  '2026-04-13',
  '2026-04-17',
  'Dusseldorf',
  'ALMANYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=23587',
  'Messe Dusseldorf',
  false
FROM categories c WHERE c.slug = 'diger'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Dubai Wood Show Mobilya',
  'Mobilya',
  '2026-04-13',
  '2026-04-15',
  'Dubai',
  'BAE',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=22779',
  'Dubai Woodshow',
  false
FROM categories c WHERE c.slug = 'mobilya-dekorasyon'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'IE expo China Su Teknolojisi',
  'Su Teknolojisi',
  '2026-04-13',
  '2026-04-15',
  'Sangay',
  'ÇIN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1472',
  'Messe Munchen',
  false
FROM categories c WHERE c.slug = 'teknoloji'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Hong Kong Electronics Fair Elektrik Elektronik fuarı Hong',
  'Elektrik Elektronik',
  '2026-04-13',
  '2026-04-16',
  'Kong',
  'ÇİN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=25033',
  'HKTDC',
  false
FROM categories c WHERE c.slug = 'teknoloji'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'TUBE Demir Çelik',
  'Demir Çelik',
  '2026-04-13',
  '2026-04-17',
  'Düsseldorf',
  'ALMANYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=2160',
  'Messe Duesseldorf',
  false
FROM categories c WHERE c.slug = 'diger'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Expo Electronica Elektrik Elektronik',
  'Elektrik Elektronik',
  '2026-04-14',
  '2026-04-16',
  'Moskova',
  'RUSYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24989',
  'Crocus Expo',
  false
FROM categories c WHERE c.slug = 'teknoloji'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Taipei Ampa Otomotiv ve Yan Sanayii',
  'Otomotiv ve Yan Sanayii',
  '2026-04-14',
  '2026-04-17',
  'Taipei',
  'TAIWAN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=804',
  'Taipei Int’I',
  false
FROM categories c WHERE c.slug = 'otomotiv'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'IFH / INTHERM Enerji Isı ve Havalandırma',
  'Enerji Isı ve Havalandırma',
  '2026-04-14',
  '2026-04-17',
  'Nurnberg',
  'ALMANYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=2864',
  'GHM',
  false
FROM categories c WHERE c.slug = 'enerji'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'AutoTronicsTaipei Otomotiv ve Yan Sanayii',
  'Otomotiv ve Yan Sanayii',
  '2026-04-14',
  '2026-04-17',
  'Taipei',
  'TAIWAN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=3543',
  'Taitra',
  false
FROM categories c WHERE c.slug = 'otomotiv'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Aircraft Interiors Expo Havacılık',
  'Havacılık',
  '2026-04-14',
  '2026-04-16',
  'Hamburg',
  'ALMANYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=21612',
  'Reed Exhibitions',
  false
FROM categories c WHERE c.slug = 'savunma-havacilik'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'World Food Warsaw Gıda',
  'Gıda',
  '2026-04-14',
  '2026-04-16',
  'Varsova',
  'POLONYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24179',
  'Expo Global Fuarcilik',
  false
FROM categories c WHERE c.slug = 'gida-icecek'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  '139. Çin Canton Fuarı Ticaret',
  'Ticaret',
  '2026-04-15',
  '2026-05-05',
  'Guangzhou',
  'ÇİN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24873',
  'Canton Fair',
  false
FROM categories c WHERE c.slug = 'diger'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Çin Canton Fuarı (Canton Fair) Ticaret fuarı Guangzhou / Pazhou',
  'Ticaret',
  '2026-04-15',
  '2026-04-19',
  'Complex',
  'ÇİN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=592',
  'ICECF',
  false
FROM categories c WHERE c.slug = 'diger'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Fibo Koln Spor',
  'Spor',
  '2026-04-16',
  '2026-04-19',
  'Koln',
  'ALMANYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=23590',
  'Reed Expo',
  false
FROM categories c WHERE c.slug = 'diger'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'International Property Show Yapı İnşaat',
  'Yapı İnşaat',
  '2026-04-19',
  '2026-04-21',
  'Dubai',
  'BAE',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=22974',
  'Strategic',
  false
FROM categories c WHERE c.slug = 'insaat-yapi'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Hannover Messe Makina ve Teknik',
  'Makina ve Teknik',
  '2026-04-20',
  '2026-04-24',
  'Hannover',
  'ALMANYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=142',
  'Hannover Messe',
  false
FROM categories c WHERE c.slug = 'diger'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'ChinaPlas 2026 Plastik Kauçuk',
  'Plastik Kauçuk',
  '2026-04-21',
  '2026-04-24',
  'Shanghai',
  'ÇİN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=23557',
  'Adsale',
  false
FROM categories c WHERE c.slug = 'ambalaj-plastik'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'UITP Summit Elektrik Elektronik',
  'Elektrik Elektronik',
  '2026-04-21',
  '2026-04-23',
  'Hamburg',
  'ALMANYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24714',
  'Advancing Public',
  false
FROM categories c WHERE c.slug = 'teknoloji'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'INTERTOOL Makina ve Teknik fuarı Messe',
  'Makina ve Teknik',
  '2026-04-21',
  '2026-04-24',
  'Wels',
  'AVUSTURYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=21514',
  'Reed Elsevier',
  false
FROM categories c WHERE c.slug = 'diger'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Nepcon Microelektronics Elektrik Elektronik',
  'Elektrik Elektronik',
  '2026-04-21',
  '2026-04-23',
  'Sangay',
  'ÇİN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=3858',
  'Reed Exhibitions',
  false
FROM categories c WHERE c.slug = 'teknoloji'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'I Saloni Milano Mobilya Fuarı Mobilya',
  'Mobilya',
  '2026-04-21',
  '2026-04-26',
  'Milano',
  'ITALYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=22307',
  'Salone del Mobile',
  false
FROM categories c WHERE c.slug = 'mobilya-dekorasyon'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'EUROCUCINA Mobilya',
  'Mobilya',
  '2026-04-21',
  '2026-04-26',
  'Milano',
  'İTALYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=25016',
  'Salone Del Mobile',
  false
FROM categories c WHERE c.slug = 'mobilya-dekorasyon'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Bathroom Milano Mobilya',
  'Mobilya',
  '2026-04-21',
  '2026-04-26',
  'Milano',
  'İTALYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=25017',
  'Salone Del Mobile',
  false
FROM categories c WHERE c.slug = 'mobilya-dekorasyon'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Seafood Expo Global Gıda',
  'Gıda',
  '2026-04-21',
  '2026-04-23',
  'Barcelona',
  'İSPANYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=24896',
  'SeaFood Expo',
  false
FROM categories c WHERE c.slug = 'gida-icecek'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'CCMT Shanghai 2026 Makina ve Teknik',
  'Makina ve Teknik',
  '2026-04-21',
  '2026-04-25',
  'Shanghai',
  'ÇİN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=25055',
  'CMTBA',
  false
FROM categories c WHERE c.slug = 'diger'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'MACFRUT Gıda',
  'Gıda',
  '2026-04-21',
  '2026-04-23',
  'Rimini',
  'ITALYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=21495',
  'Cesena Fiera',
  false
FROM categories c WHERE c.slug = 'gida-icecek'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Metal China Demir Çelik',
  'Demir Çelik',
  '2026-05-06',
  '2026-05-09',
  'Shanghai',
  'ÇİN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=25049',
  'Foundry Association',
  false
FROM categories c WHERE c.slug = 'diger'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'SIAL CHINA Gıda',
  'Gıda',
  '2026-05-18',
  '2026-05-20',
  'Shanghai',
  'ÇIN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=21191',
  'Comexposium',
  false
FROM categories c WHERE c.slug = 'gida-icecek'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Automechanika Frankfurt Otomotiv ve Yan Sanayii',
  'Otomotiv ve Yan Sanayii',
  '2026-09-08',
  '2026-09-12',
  'Frankfurt',
  'ALMANYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=781',
  'Messe Frankfurt',
  false
FROM categories c WHERE c.slug = 'otomotiv'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Bauma China 2026 Yapı İnşaat',
  'Yapı İnşaat',
  '2026-11-24',
  '2026-11-27',
  'Sangay',
  'ÇIN',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=857',
  'Messe Munchen',
  false
FROM categories c WHERE c.slug = 'insaat-yapi'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'Bau 2027 Yapı İnşaat',
  'Yapı İnşaat',
  '2027-01-11',
  '2027-01-15',
  'Munih',
  'ALMANYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1033',
  'Messe Muenchen',
  false
FROM categories c WHERE c.slug = 'insaat-yapi'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'ISH Enerji Isı ve Havalandırma',
  'Enerji Isı ve Havalandırma',
  '2027-03-15',
  '2027-03-19',
  'Frankfurt',
  'ALMANYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=133',
  'Frankfurt Messe',
  false
FROM categories c WHERE c.slug = 'enerji'
ON CONFLICT DO NOTHING;

INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  'BAUMA Munih 2028 Yapı İnşaat',
  'Yapı İnşaat',
  '2028-04-03',
  '2028-04-09',
  'Münih',
  'ALMANYA',
  c.id,
  'fuartakip.com',
  'https://fuartakip.com/fuarlar/fuarturdetay.asp?ID=1912',
  'Messe München',
  false
FROM categories c WHERE c.slug = 'insaat-yapi'
ON CONFLICT DO NOTHING;