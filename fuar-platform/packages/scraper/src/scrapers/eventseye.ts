// EventsEye Scraper - Simpler site with less bot protection
import 'dotenv/config'
import { PlaywrightCrawler, Configuration } from 'crawlee'
import { createClient, SupabaseClient } from '@supabase/supabase-js'
import pino from 'pino'

const logger = pino({
  level: process.env.LOG_LEVEL || 'info',
  transport: {
    target: 'pino-pretty',
    options: { colorize: true }
  }
})

interface ScrapedFair {
  name: string
  description?: string
  startDate: string
  endDate: string
  city: string
  countryCode: string
  venue?: string
  categories: string[]
  websiteUrl?: string
  logoUrl?: string
  sourceId: string
  sourceUrl: string
}

const CONFIG = {
  source: 'eventseye',
  baseUrl: 'https://www.eventseye.com',
  maxConcurrency: 1,
  maxRequestsPerMinute: 10
}

// Country code mapping
const countryMap: Record<string, string> = {
  'germany': 'DE', 'france': 'FR', 'italy': 'IT', 'spain': 'ES',
  'united kingdom': 'GB', 'uk': 'GB', 'usa': 'US', 'united states': 'US',
  'china': 'CN', 'japan': 'JP', 'turkey': 'TR', 'türkiye': 'TR',
  'netherlands': 'NL', 'belgium': 'BE', 'austria': 'AT', 'switzerland': 'CH',
  'poland': 'PL', 'czech republic': 'CZ', 'brazil': 'BR', 'mexico': 'MX',
  'india': 'IN', 'south korea': 'KR', 'australia': 'AU', 'canada': 'CA',
  'russia': 'RU', 'uae': 'AE', 'united arab emirates': 'AE', 'dubai': 'AE',
  'singapore': 'SG', 'hong kong': 'HK', 'taiwan': 'TW', 'thailand': 'TH',
  'indonesia': 'ID', 'malaysia': 'MY', 'vietnam': 'VN', 'philippines': 'PH',
  'portugal': 'PT', 'greece': 'GR', 'sweden': 'SE', 'norway': 'NO',
  'denmark': 'DK', 'finland': 'FI', 'ireland': 'IE', 'argentina': 'AR'
}

function getCountryCode(text: string): string {
  const lower = text.toLowerCase()
  for (const [country, code] of Object.entries(countryMap)) {
    if (lower.includes(country)) return code
  }
  return 'XX'
}

function parseDate(dateStr: string): { startDate: string; endDate: string } {
  // Format: "Apr 15 - 18, 2026" or "April 15-18, 2026" or "15-18 Apr 2026"
  const now = new Date()
  const year = now.getFullYear()
  
  try {
    // Try to extract dates
    const monthMatch = dateStr.match(/(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)/i)
    const daysMatch = dateStr.match(/(\d{1,2})\s*[-–]\s*(\d{1,2})/)
    const yearMatch = dateStr.match(/20\d{2}/)
    
    if (monthMatch && daysMatch) {
      const month = monthMatch[1]
      const startDay = daysMatch[1]
      const endDay = daysMatch[2]
      const eventYear = yearMatch ? yearMatch[0] : year.toString()
      
      const monthNum = new Date(`${month} 1, 2000`).getMonth() + 1
      const monthStr = monthNum.toString().padStart(2, '0')
      
      return {
        startDate: `${eventYear}-${monthStr}-${startDay.padStart(2, '0')}`,
        endDate: `${eventYear}-${monthStr}-${endDay.padStart(2, '0')}`
      }
    }
  } catch (e) {
    // Fallback
  }
  
  // Fallback to next month
  const nextMonth = new Date(now.getTime() + 30 * 24 * 60 * 60 * 1000)
  const fallback = nextMonth.toISOString().split('T')[0]
  return { startDate: fallback, endDate: fallback }
}

function generateSlug(name: string): string {
  return name
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '')
    .substring(0, 100)
}

class EventsEyeScraper {
  private supabase: SupabaseClient
  private existingSlugs: Set<string> = new Set()
  private stats = { found: 0, added: 0, skipped: 0, errors: 0 }

  constructor() {
    this.supabase = createClient(
      process.env.SUPABASE_URL!,
      process.env.SUPABASE_SERVICE_ROLE_KEY!
    )
  }

  private async loadExistingSlugs() {
    const { data } = await this.supabase.from('fairs').select('slug')
    if (data) {
      this.existingSlugs = new Set(data.map(f => f.slug))
    }
    logger.info({ count: this.existingSlugs.size }, 'Loaded existing slugs')
  }

  private async saveFair(fair: ScrapedFair): Promise<boolean> {
    try {
      // Check if exists by source
      const { data: existing } = await this.supabase
        .from('fairs')
        .select('id')
        .eq('source', CONFIG.source)
        .eq('source_id', fair.sourceId)
        .single()

      if (existing) {
        logger.debug({ name: fair.name }, 'Fair already exists, skipping')
        this.stats.skipped++
        return false
      }

      // Generate unique slug
      let slug = generateSlug(fair.name)
      let suffix = 1
      while (this.existingSlugs.has(slug)) {
        slug = `${generateSlug(fair.name)}-${suffix++}`
      }
      this.existingSlugs.add(slug)

      // Insert
      const { error } = await this.supabase.from('fairs').insert({
        name: fair.name,
        slug,
        description: fair.description,
        start_date: fair.startDate,
        end_date: fair.endDate,
        city: fair.city,
        country_code: fair.countryCode,
        venue: fair.venue,
        categories: fair.categories,
        website_url: fair.websiteUrl,
        logo_url: fair.logoUrl,
        source: CONFIG.source,
        source_id: fair.sourceId,
        source_url: fair.sourceUrl,
        last_scraped_at: new Date().toISOString()
      })

      if (error) throw error

      logger.info({ name: fair.name, city: fair.city }, 'Fair added')
      this.stats.added++
      return true
    } catch (e) {
      logger.error({ error: e, name: fair.name }, 'Failed to save fair')
      this.stats.errors++
      return false
    }
  }

  async run() {
    await this.loadExistingSlugs()

    const configuration = new Configuration({ persistStorage: false })
    
    const crawler = new PlaywrightCrawler({
      launchContext: {
        launchOptions: { headless: true }
      },
      maxConcurrency: CONFIG.maxConcurrency,
      maxRequestsPerMinute: CONFIG.maxRequestsPerMinute,
      requestHandlerTimeoutSecs: 60,
      
      requestHandler: async ({ page, request, log }) => {
        log.info(`Processing: ${request.url}`)
        
        await page.waitForTimeout(2000 + Math.random() * 2000)
        
        // Wait for content
        await page.waitForSelector('body', { timeout: 30000 })
        
        // Extract fairs from the page
        const fairs = await page.evaluate(() => {
          const results: any[] = []
          
          // Try various selectors for fair listings
          const rows = document.querySelectorAll('tr, .event-item, .fair-item, [class*="event"], [class*="fair"]')
          
          rows.forEach((row, index) => {
            const nameEl = row.querySelector('a[href*="fair"], a[href*="event"], h3, h4, .title, .name')
            const name = nameEl?.textContent?.trim()
            
            if (name && name.length > 3 && name.length < 200) {
              const link = nameEl?.getAttribute('href') || ''
              const text = row.textContent || ''
              
              results.push({
                name,
                link,
                text: text.substring(0, 500),
                index
              })
            }
          })
          
          return results.slice(0, 50) // Limit
        })
        
        log.info(`Found ${fairs.length} potential fairs`)
        
        for (const item of fairs) {
          this.stats.found++
          
          const { startDate, endDate } = parseDate(item.text)
          const countryCode = getCountryCode(item.text)
          
          // Extract city from text (simplified)
          const cityMatch = item.text.match(/(?:in|at)\s+([A-Z][a-z]+(?:\s+[A-Z][a-z]+)?)/i)
          const city = cityMatch ? cityMatch[1] : 'Unknown'
          
          const fair: ScrapedFair = {
            name: item.name,
            description: item.text.substring(0, 500),
            startDate,
            endDate,
            city,
            countryCode,
            categories: [],
            sourceId: `eventseye-${item.index}-${Date.now()}`,
            sourceUrl: request.url
          }
          
          await this.saveFair(fair)
        }
      },
      
      failedRequestHandler: ({ request, log }) => {
        log.error(`Failed: ${request.url}`)
        this.stats.errors++
      }
    }, configuration)

    // Start with trade show listing pages
    const startUrls = [
      `${CONFIG.baseUrl}/fairs/trade-shows-germany.html`,
      `${CONFIG.baseUrl}/fairs/trade-shows-france.html`,
      `${CONFIG.baseUrl}/fairs/trade-shows-italy.html`,
      `${CONFIG.baseUrl}/fairs/trade-shows-turkey.html`
    ]

    logger.info({ urls: startUrls.length }, 'Starting EventsEye crawler')
    
    try {
      await crawler.run(startUrls)
    } catch (e) {
      logger.error({ error: e }, 'Crawler error')
    }

    logger.info({ stats: this.stats }, 'Scraper finished')
    return this.stats
  }
}

async function main() {
  logger.info('Starting EventsEye scraper')
  const scraper = new EventsEyeScraper()
  await scraper.run()
}

main().catch(e => {
  console.error('Fatal:', e)
  process.exit(1)
})
