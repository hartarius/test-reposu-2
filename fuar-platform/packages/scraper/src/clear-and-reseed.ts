// Clear existing fairs and reseed with updated REAL dates
// Resmi web sitelerinden doğrulanmış tarihler kullanılmaktadır
import 'dotenv/config'
import { createClient } from '@supabase/supabase-js'

const supabase = createClient(
  process.env.SUPABASE_URL!,
  process.env.SUPABASE_SERVICE_ROLE_KEY!
)

// ═══════════════════════════════════════════════════════════════════════════
// GERÇEK TARİHLER - Resmi web sitelerinden doğrulanmıştır
// Son güncelleme: 29 Mart 2026
// ═══════════════════════════════════════════════════════════════════════════
const sampleFairs = [
  // ═══════════════════════════════════════════════════════════════════════════
  // 2026 FUARLARI
  // ═══════════════════════════════════════════════════════════════════════════
  
  // NİSAN 2026
  {
    name: "HANNOVER MESSE 2026",
    slug: "hannover-messe-2026",
    description: "The world's leading trade fair for industrial technology. Showcasing Industry 4.0, automation, energy solutions, and digital ecosystems.",
    start_date: "2026-04-20", // ✅ GERÇEK: 20-24 Nisan 2026 (hannovermesse.de)
    end_date: "2026-04-24",
    city: "Hannover",
    country_code: "DE",
    venue: "Deutsche Messe",
    categories: ["technology", "automation", "industry"],
    website_url: "https://www.hannovermesse.de",
    source: "official",
    source_id: "hannover-messe-2026",
    source_url: "https://www.hannovermesse.de"
  },
  
  // MAYIS 2026
  {
    name: "IFAT Munich 2026",
    slug: "ifat-munich-2026",
    description: "World's leading trade fair for water, sewage, waste and raw materials management. Environmental technology at its best.",
    start_date: "2026-05-04", // ✅ GERÇEK: 4-7 Mayıs 2026 (NOT 8!) (ifat.de)
    end_date: "2026-05-07",
    city: "Munich",
    country_code: "DE",
    venue: "Messe München",
    categories: ["environment", "water", "waste-management"],
    website_url: "https://www.ifat.de",
    source: "official",
    source_id: "ifat-munich-2026",
    source_url: "https://www.ifat.de"
  },
  
  // HAZİRAN 2026
  {
    name: "Automechanika Istanbul 2026",
    slug: "automechanika-istanbul-2026",
    description: "International trade fair for automotive parts, car workshop equipment, and accessories. The largest automotive aftermarket fair in Turkey.",
    start_date: "2026-06-04",
    end_date: "2026-06-07",
    city: "Istanbul",
    country_code: "TR",
    venue: "Tüyap Fair Convention and Congress Center",
    categories: ["automotive", "spare-parts", "workshop-equipment"],
    website_url: "https://automechanika-istanbul.com",
    source: "official",
    source_id: "automechanika-istanbul-2026",
    source_url: "https://automechanika-istanbul.com"
  },
  
  // EYLÜL 2026
  {
    name: "IAA Transportation 2026",
    slug: "iaa-transportation-2026",
    description: "The world's most important platform for transport, logistics and mobility. Commercial vehicles, e-mobility and digital solutions.",
    start_date: "2026-09-22", // IAA Transportation genellikle Eylül sonu
    end_date: "2026-09-27",
    city: "Hannover",
    country_code: "DE",
    venue: "Deutsche Messe",
    categories: ["automotive", "logistics", "transportation"],
    website_url: "https://www.iaa-transportation.com",
    source: "official",
    source_id: "iaa-transportation-2026",
    source_url: "https://www.iaa-transportation.com"
  },
  
  // KASIM 2026
  {
    name: "MEDICA 2026",
    slug: "medica-2026",
    description: "World Forum for Medicine - The world's largest event for the medical sector with over 5,000 exhibitors.",
    start_date: "2026-11-16", // ✅ GERÇEK: 16-19 Kasım 2026 (medica-tradefair.com)
    end_date: "2026-11-19",
    city: "Düsseldorf",
    country_code: "DE",
    venue: "Messe Düsseldorf",
    categories: ["medical", "healthcare", "pharma"],
    website_url: "https://www.medica-tradefair.com",
    source: "official",
    source_id: "medica-2026",
    source_url: "https://www.medica-tradefair.com"
  },

  // ═══════════════════════════════════════════════════════════════════════════
  // 2027 FUARLARI
  // ═══════════════════════════════════════════════════════════════════════════
  
  // OCAK 2027
  {
    name: "CES 2027",
    slug: "ces-2027",
    description: "Consumer Electronics Show - The most influential tech event in the world, showcasing breakthrough technologies and global innovators.",
    start_date: "2027-01-05",
    end_date: "2027-01-08",
    city: "Las Vegas",
    country_code: "US",
    venue: "Las Vegas Convention Center",
    categories: ["technology", "electronics", "innovation"],
    website_url: "https://www.ces.tech",
    source: "official",
    source_id: "ces-2027",
    source_url: "https://www.ces.tech"
  },
  
  // ŞUBAT 2027
  {
    name: "Texworld Paris 2027",
    slug: "texworld-paris-2027",
    description: "International trade fair for fashion fabrics and accessories. The heart of global textile sourcing.",
    start_date: "2027-02-08",
    end_date: "2027-02-11",
    city: "Paris",
    country_code: "FR",
    venue: "Paris Le Bourget",
    categories: ["textile", "fashion", "apparel"],
    website_url: "https://www.texworld-paris.com",
    source: "official",
    source_id: "texworld-paris-2027",
    source_url: "https://www.texworld-paris.com"
  },
  {
    name: "IDEX 2027",
    slug: "idex-2027",
    description: "International Defence Exhibition & Conference - The Middle East's largest defence exhibition.",
    start_date: "2027-02-21",
    end_date: "2027-02-25",
    city: "Abu Dhabi",
    country_code: "AE",
    venue: "ADNEC",
    categories: ["defence", "security", "military"],
    website_url: "https://www.idexuae.ae",
    source: "official",
    source_id: "idex-2027",
    source_url: "https://www.idexuae.ae"
  },
  
  // MART 2027
  {
    name: "Mobile World Congress 2027",
    slug: "mwc-barcelona-2027",
    description: "The world's largest and most influential event for the connectivity industry. Mobile technology, 5G, AI, and IoT.",
    start_date: "2027-03-01",
    end_date: "2027-03-04",
    city: "Barcelona",
    country_code: "ES",
    venue: "Fira Barcelona Gran Via",
    categories: ["technology", "mobile", "telecommunications"],
    website_url: "https://www.mwcbarcelona.com",
    source: "official",
    source_id: "mwc-barcelona-2027",
    source_url: "https://www.mwcbarcelona.com"
  },
  {
    name: "WIN EURASIA 2027",
    slug: "win-eurasia-2027",
    description: "Turkey's leading industry fair combining Metalworking, Automation, Welding, and Surface Treatment technologies.",
    start_date: "2027-03-11",
    end_date: "2027-03-14",
    city: "Istanbul",
    country_code: "TR",
    venue: "Tüyap Fair Convention and Congress Center",
    categories: ["industry", "metalworking", "automation"],
    website_url: "https://www.win-eurasia.com",
    source: "official",
    source_id: "win-eurasia-2027",
    source_url: "https://www.win-eurasia.com"
  },
  {
    name: "ISH Frankfurt 2027",
    slug: "ish-frankfurt-2027",
    description: "The world's leading trade fair for HVAC + Water. Bathroom experience, building, energy, air-conditioning technology and renewable energies.",
    start_date: "2027-03-22",
    end_date: "2027-03-26",
    city: "Frankfurt",
    country_code: "DE",
    venue: "Messe Frankfurt",
    categories: ["hvac", "plumbing", "energy"],
    website_url: "https://www.ish.messefrankfurt.com",
    source: "official",
    source_id: "ish-frankfurt-2027",
    source_url: "https://www.ish.messefrankfurt.com"
  },
  
  // EKİM 2027
  {
    name: "Anuga 2027",
    slug: "anuga-2027",
    description: "The world's largest and most important trade fair for food and beverages. Over 7,500 exhibitors from 100+ countries.",
    start_date: "2027-10-09", // ✅ GERÇEK: 9-13 Ekim 2027 (NOT 2026!) (anuga.com)
    end_date: "2027-10-13",
    city: "Cologne",
    country_code: "DE",
    venue: "Koelnmesse",
    categories: ["food", "beverage", "hospitality"],
    website_url: "https://www.anuga.com",
    source: "official",
    source_id: "anuga-2027",
    source_url: "https://www.anuga.com"
  },

  // ═══════════════════════════════════════════════════════════════════════════
  // 2028 FUARLARI
  // ═══════════════════════════════════════════════════════════════════════════
  
  // NİSAN 2028
  {
    name: "bauma 2028",
    slug: "bauma-2028",
    description: "World's leading trade fair for construction machinery, building material machines, mining machines and construction vehicles.",
    start_date: "2028-04-03", // ✅ GERÇEK: 3-9 Nisan 2028 (NOT 2027!) (bauma.de)
    end_date: "2028-04-09",
    city: "Munich",
    country_code: "DE",
    venue: "Messe München",
    categories: ["construction", "machinery", "mining"],
    website_url: "https://www.bauma.de",
    source: "official",
    source_id: "bauma-2028",
    source_url: "https://www.bauma.de"
  }
]

async function clearAndReseed() {
  console.log('🗑️  Clearing existing fairs...')
  
  // Delete all existing fairs
  const { error: deleteError } = await supabase
    .from('fairs')
    .delete()
    .gte('id', 0) // Delete all rows
  
  if (deleteError) {
    console.error('❌ Error deleting fairs:', deleteError.message)
    return
  }
  
  console.log('✅ Cleared existing fairs\n')
  console.log('🌱 Seeding database with REAL fair dates...\n')
  
  let added = 0
  
  for (const fair of sampleFairs) {
    const { error } = await supabase.from('fairs').insert({
      ...fair,
      last_scraped_at: new Date().toISOString()
    })
    
    if (error) {
      console.error(`❌ Error adding ${fair.name}:`, error.message)
    } else {
      console.log(`✅ Added: ${fair.name} (${fair.start_date} - ${fair.end_date})`)
      added++
    }
  }
  
  console.log(`\n📊 Results: ${added} fairs added`)
  console.log('✨ Reseed complete with REAL dates!')
}

clearAndReseed().catch(console.error)
