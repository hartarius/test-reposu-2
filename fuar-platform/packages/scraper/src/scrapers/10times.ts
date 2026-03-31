// 10times.com Scraper
// Production-grade scraper with anti-bot protection, rate limiting, and error handling

import 'dotenv/config'
import { PlaywrightCrawler, Dataset, RequestQueue, Configuration } from 'crawlee'
import { createClient, SupabaseClient } from '@supabase/supabase-js'
import pino from 'pino'
import { 
  generateSlug, 
  parseLocation, 
  parseDateRange, 
  extractSourceId,
  normalizeCategory,
  getCountryCode
} from '../utils/parser.js'
import { 
  generateFingerprint, 
  generateContentHash,
  findBestMatch
} from '../utils/dedup.js'

// Logger setup
const logger = pino({
  level: process.env.LOG_LEVEL || 'info',
  transport: {
    target: 'pino-pretty',
    options: { colorize: true }
  }
})

// Types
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

interface ScraperStats {
  fairsFound: number
  fairsNew: number
  fairsUpdated: number
  fairsSkipped: number
  errors: string[]
}

// Configuration
const CONFIG = {
  source: '10times',
  baseUrl: 'https://10times.com',
  categories: [
    'technology',
    'textile-apparel-fashion',
    'food-beverage',
    'automotive',
    'medical-pharma',
    'building-construction',
    'agriculture',
    'energy-environment',
    'travel-tourism',
    'furniture-home-furnishings',
    'packaging',
    'machines-tools',
    'beauty-cosmetics',
    'electronics',
    'logistics-transportation'
  ],
  maxConcurrency: 2,
  maxRequestsPerMinute: 15,
  maxRetries: 5,
  requestTimeoutSecs: 60
}

/**
 * Main scraper class for 10times.com
 */
export class TenTimesScraper {
  private supabase: SupabaseClient
  private stats: ScraperStats
  private runId: number | null = null
  private existingSlugs: Set<string> = new Set()

  constructor() {
    this.supabase = createClient(
      process.env.SUPABASE_URL!,
      process.env.SUPABASE_SERVICE_ROLE_KEY!
    )
    
    this.stats = {
      fairsFound: 0,
      fairsNew: 0,
      fairsUpdated: 0,
      fairsSkipped: 0,
      errors: []
    }
  }

  /**
   * Start scraper run and record in database
   */
  private async startRun(): Promise<void> {
    const { data, error } = await this.supabase
      .from('scraper_runs')
      .insert({
        source: CONFIG.source,
        status: 'running',
        metadata: { categories: CONFIG.categories }
      })
      .select('id')
      .single()
    
    if (error) throw error
    this.runId = data.id
    logger.info({ runId: this.runId }, 'Scraper run started')
  }

  /**
   * Complete scraper run
   */
  private async completeRun(status: 'completed' | 'failed', errorMessage?: string): Promise<void> {
    if (!this.runId) return
    
    await this.supabase
      .from('scraper_runs')
      .update({
        status,
        fairs_found: this.stats.fairsFound,
        fairs_new: this.stats.fairsNew,
        fairs_updated: this.stats.fairsUpdated,
        fairs_skipped: this.stats.fairsSkipped,
        error_message: errorMessage,
        completed_at: new Date().toISOString(),
        metadata: {
          categories: CONFIG.categories,
          errors: this.stats.errors.slice(0, 100) // Limit stored errors
        }
      })
      .eq('id', this.runId)
    
    logger.info({ runId: this.runId, status, stats: this.stats }, 'Scraper run completed')
  }

  /**
   * Load existing slugs for deduplication
   */
  private async loadExistingSlugs(): Promise<void> {
    const { data } = await this.supabase
      .from('fairs')
      .select('slug')
    
    if (data) {
      this.existingSlugs = new Set(data.map(f => f.slug))
    }
    
    logger.info({ count: this.existingSlugs.size }, 'Loaded existing slugs')
  }

  /**
   * Process and save scraped fair
   */
  private async processFair(fair: ScrapedFair): Promise<void> {
    try {
      this.stats.fairsFound++
      
      // Check for existing by source
      const { data: existingBySource } = await this.supabase
        .from('fairs')
        .select('id, source_hash')
        .eq('source', CONFIG.source)
        .eq('source_id', fair.sourceId)
        .single()
      
      // Generate content hash
      const contentHash = generateContentHash({
        name: fair.name,
        description: fair.description,
        startDate: fair.startDate,
        endDate: fair.endDate,
        city: fair.city,
        categories: fair.categories
      })
      
      if (existingBySource) {
        // Check if content changed
        if (existingBySource.source_hash === contentHash) {
          logger.debug({ fairId: existingBySource.id }, 'Fair unchanged, skipping')
          this.stats.fairsSkipped++
          return
        }
        
        // Update existing
        await this.supabase
          .from('fairs')
          .update({
            name: fair.name,
            description: fair.description,
            start_date: fair.startDate,
            end_date: fair.endDate,
            city: fair.city,
            country_code: fair.countryCode,
            venue: fair.venue,
            categories: fair.categories,
            website_url: fair.websiteUrl,
            logo_url: fair.logoUrl,
            source_hash: contentHash,
            last_scraped_at: new Date().toISOString()
          })
          .eq('id', existingBySource.id)
        
        logger.info({ fairId: existingBySource.id, name: fair.name }, 'Fair updated')
        this.stats.fairsUpdated++
        return
      }
      
      // Check for fuzzy duplicates
      const year = new Date(fair.startDate).getFullYear()
      const fingerprint = generateFingerprint(fair.name, fair.city, year)
      
      const { data: existingByFingerprint } = await this.supabase
        .from('fair_fingerprints')
        .select('fair_id')
        .eq('fingerprint', fingerprint)
        .single()
      
      if (existingByFingerprint) {
        logger.debug({ name: fair.name, fingerprint }, 'Duplicate detected by fingerprint')
        this.stats.fairsSkipped++
        return
      }
      
      // Check potential fuzzy matches in same country/date range
      const { data: potentialMatches } = await this.supabase
        .from('fairs')
        .select('id, name, city, start_date')
        .eq('country_code', fair.countryCode)
        .gte('start_date', fair.startDate)
        .lte('start_date', fair.endDate)
        .limit(50)
      
      if (potentialMatches && potentialMatches.length > 0) {
        const { match, score } = findBestMatch(
          { name: fair.name, city: fair.city, startDate: fair.startDate },
          potentialMatches.map(p => ({
            id: p.id,
            name: p.name,
            city: p.city,
            startDate: p.start_date
          }))
        )
        
        if (match) {
          logger.info(
            { newName: fair.name, matchName: match.name, score },
            'Fuzzy duplicate detected'
          )
          this.stats.fairsSkipped++
          return
        }
      }
      
      // Generate unique slug
      const slug = generateSlug(fair.name, this.existingSlugs)
      this.existingSlugs.add(slug)
      
      // Insert new fair
      const { data: newFair, error } = await this.supabase
        .from('fairs')
        .insert({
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
          source_hash: contentHash,
          last_scraped_at: new Date().toISOString()
        })
        .select('id')
        .single()
      
      if (error) throw error
      
      // Add fingerprint
      await this.supabase
        .from('fair_fingerprints')
        .insert({
          fair_id: newFair.id,
          fingerprint
        })
      
      logger.info({ fairId: newFair.id, name: fair.name, slug }, 'New fair added')
      this.stats.fairsNew++
      
    } catch (error) {
      const errorMsg = `Failed to process fair "${fair.name}": ${error instanceof Error ? error.message : 'Unknown error'}`
      logger.error({ error, fair: fair.name }, errorMsg)
      this.stats.errors.push(errorMsg)
    }
  }

  /**
   * Run the scraper
   */
  async run(): Promise<ScraperStats> {
    try {
      await this.startRun()
      await this.loadExistingSlugs()
      
      // Configure Crawlee
      const configuration = new Configuration({
        persistStorage: false,
        logLevel: 'INFO'
      })
      
      const crawler = new PlaywrightCrawler({
        // Browser configuration
        launchContext: {
          launchOptions: {
            headless: true,
            args: [
              '--disable-blink-features=AutomationControlled',
              '--disable-features=IsolateOrigins,site-per-process'
            ]
          }
        },
        
        // Browser pool defaults (fingerprinting disabled to avoid config errors)
        
        // Rate limiting
        maxConcurrency: CONFIG.maxConcurrency,
        maxRequestsPerMinute: CONFIG.maxRequestsPerMinute,
        
        // Retry logic
        maxRequestRetries: CONFIG.maxRetries,
        requestHandlerTimeoutSecs: CONFIG.requestTimeoutSecs,
        
        // Session management
        useSessionPool: true,
        sessionPoolOptions: {
          maxPoolSize: 10,
          sessionOptions: {
            maxUsageCount: 50,
            maxErrorScore: 3
          }
        },
        
        // Request handler
        requestHandler: async ({ page, request, log, session }) => {
          log.info(`Processing: ${request.url}`)
          
          // Random delay to appear more human
          await page.waitForTimeout(1000 + Math.random() * 2000)
          
          // Check if we're on a list page or detail page
          const isListPage = request.url.includes('-trade-shows') || 
                            request.url.includes('/category/') ||
                            request.url.includes('/events/')
          
          if (isListPage) {
            await this.handleListPage(page, request, log)
          } else if (request.url.includes('/event/') || request.url.includes('/e/')) {
            await this.handleDetailPage(page, request, log)
          }
        },
        
        // Error handling
        failedRequestHandler: ({ request, log, error }) => {
          log.error({ url: request.url, error }, 'Request failed')
          this.stats.errors.push(`Failed to fetch ${request.url}: ${error?.message || 'Unknown error'}`)
        }
      }, configuration)
      
      // Build start URLs
      const startUrls = CONFIG.categories.map(
        cat => `${CONFIG.baseUrl}/${cat}-trade-shows`
      )
      
      logger.info({ urls: startUrls.length }, 'Starting crawler')
      await crawler.run(startUrls)
      
      await this.completeRun('completed')
      
    } catch (error) {
      const errorMsg = error instanceof Error ? error.message : 'Unknown error'
      logger.error({ error }, 'Scraper failed')
      await this.completeRun('failed', errorMsg)
    }
    
    return this.stats
  }

  /**
   * Handle list page (category/search results)
   */
  private async handleListPage(
    page: import('playwright').Page,
    request: import('crawlee').Request,
    log: import('crawlee').Log
  ): Promise<void> {
    try {
      // Wait for event cards to load
      await page.waitForSelector('.event-card, .listing-item, [data-event-id]', {
        timeout: 15000
      })
      
      // Extract fair links
      const fairLinks = await page.$$eval(
        'a[href*="/event/"], a[href*="/e/"]',
        (links) => links
          .map(link => link.getAttribute('href'))
          .filter((href): href is string => !!href && !href.includes('javascript'))
      )
      
      log.info(`Found ${fairLinks.length} fair links on ${request.url}`)
      
      // Add to queue
      const queue = await RequestQueue.open()
      for (const link of fairLinks.slice(0, 50)) { // Limit per page
        const fullUrl = link.startsWith('http') ? link : `${CONFIG.baseUrl}${link}`
        await queue.addRequest({ url: fullUrl })
      }
      
      // Handle pagination
      const nextPageLink = await page.$('a.pagination-next, a[rel="next"], .next-page a')
      if (nextPageLink) {
        const nextUrl = await nextPageLink.getAttribute('href')
        if (nextUrl) {
          const fullNextUrl = nextUrl.startsWith('http') ? nextUrl : `${CONFIG.baseUrl}${nextUrl}`
          await queue.addRequest({ url: fullNextUrl })
          log.info(`Added next page: ${fullNextUrl}`)
        }
      }
      
    } catch (error) {
      log.warn({ url: request.url, error }, 'Failed to extract fair links')
    }
  }

  /**
   * Handle detail page (individual fair)
   */
  private async handleDetailPage(
    page: import('playwright').Page,
    request: import('crawlee').Request,
    log: import('crawlee').Log
  ): Promise<void> {
    try {
      // Wait for main content
      await page.waitForSelector('h1, .event-title, [data-event-name]', {
        timeout: 10000
      })
      
      // Extract fair data
      const fairData = await page.evaluate(() => {
        const getText = (selector: string): string => {
          const el = document.querySelector(selector)
          return el?.textContent?.trim() || ''
        }
        
        const getAttr = (selector: string, attr: string): string => {
          const el = document.querySelector(selector)
          return el?.getAttribute(attr) || ''
        }
        
        // Name
        const name = getText('h1') || 
                    getText('.event-title') ||
                    getText('[data-event-name]')
        
        // Description
        const description = getText('.event-description') ||
                          getText('[data-description]') ||
                          getText('.about-event p')
        
        // Dates
        const dateText = getText('.event-date') ||
                        getText('[data-date]') ||
                        getText('.date-info')
        
        // Location
        const location = getText('.event-location') ||
                        getText('[data-location]') ||
                        getText('.venue-info')
        
        const venue = getText('.venue-name') ||
                     getText('[data-venue]')
        
        // Categories
        const categories = Array.from(
          document.querySelectorAll('.category-tag, .event-category, [data-category]')
        ).map(el => el.textContent?.trim() || '')
         .filter(Boolean)
        
        // Website
        const websiteUrl = getAttr('a[href*="website"], .official-website a', 'href') ||
                          getAttr('a.website-link', 'href')
        
        // Logo
        const logoUrl = getAttr('.event-logo img, .logo img', 'src')
        
        return { name, description, dateText, location, venue, categories, websiteUrl, logoUrl }
      })
      
      if (!fairData.name) {
        log.warn({ url: request.url }, 'Could not extract fair name')
        return
      }
      
      // Parse extracted data
      const { startDate, endDate } = parseDateRange(fairData.dateText)
      const { city, country } = parseLocation(fairData.location)
      const countryCode = country || getCountryCode(fairData.location) || 'XX'
      
      if (!startDate || !city) {
        log.warn({ url: request.url, fairData }, 'Missing required data (date or city)')
        return
      }
      
      const fair: ScrapedFair = {
        name: fairData.name,
        description: fairData.description || undefined,
        startDate,
        endDate: endDate || startDate,
        city,
        countryCode,
        venue: fairData.venue || undefined,
        categories: fairData.categories.map(normalizeCategory).filter(Boolean),
        websiteUrl: fairData.websiteUrl || undefined,
        logoUrl: fairData.logoUrl || undefined,
        sourceId: extractSourceId(request.url, CONFIG.source),
        sourceUrl: request.url
      }
      
      await this.processFair(fair)
      
    } catch (error) {
      log.error({ url: request.url, error }, 'Failed to extract fair details')
      this.stats.errors.push(`Failed to parse ${request.url}: ${error instanceof Error ? error.message : 'Unknown'}`)
    }
  }
}

// Main execution
async function main() {
  logger.info('Starting 10times.com scraper')
  
  const scraper = new TenTimesScraper()
  const stats = await scraper.run()
  
  logger.info({ stats }, 'Scraper finished')
  
  // Exit with error code if too many failures
  if (stats.errors.length > stats.fairsNew + stats.fairsUpdated) {
    process.exit(1)
  }
}

// Run if called directly
main().catch(error => {
  console.error("RAW ERROR:", error)
  logger.fatal({ error }, 'Fatal error')
  process.exit(1)
})
