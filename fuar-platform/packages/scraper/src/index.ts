// Scraper Entry Point
// Orchestrates all scrapers with proper error handling and logging

import 'dotenv/config'
import pino from 'pino'
import { TenTimesScraper } from './scrapers/10times.js'

const logger = pino({
  level: process.env.LOG_LEVEL || 'info',
  transport: {
    target: 'pino-pretty',
    options: { colorize: true }
  }
})

// Validate environment
function validateEnv(): void {
  const required = ['SUPABASE_URL', 'SUPABASE_SERVICE_ROLE_KEY']
  const missing = required.filter(key => !process.env[key])
  
  if (missing.length > 0) {
    logger.fatal({ missing }, 'Missing required environment variables')
    process.exit(1)
  }
}

// Available scrapers
const SCRAPERS = {
  '10times': TenTimesScraper,
  // 'eventseye': EventsEyeScraper,  // TODO: Implement
  // 'fuartakip': FuarTakipScraper,  // TODO: Implement
} as const

type ScraperName = keyof typeof SCRAPERS

// Run specific scraper
async function runScraper(name: ScraperName): Promise<void> {
  const ScraperClass = SCRAPERS[name]
  
  if (!ScraperClass) {
    logger.error({ name }, 'Unknown scraper')
    return
  }
  
  logger.info({ scraper: name }, 'Starting scraper')
  const startTime = Date.now()
  
  try {
    const scraper = new ScraperClass()
    const stats = await scraper.run()
    
    const duration = Math.round((Date.now() - startTime) / 1000)
    logger.info({ scraper: name, stats, durationSecs: duration }, 'Scraper completed')
    
  } catch (error) {
    logger.error({ scraper: name, error }, 'Scraper failed')
    throw error
  }
}

// Run all scrapers
async function runAll(): Promise<void> {
  const scraperNames = Object.keys(SCRAPERS) as ScraperName[]
  
  logger.info({ scrapers: scraperNames }, 'Running all scrapers')
  
  const results: Record<string, 'success' | 'failed'> = {}
  
  for (const name of scraperNames) {
    try {
      await runScraper(name)
      results[name] = 'success'
    } catch {
      results[name] = 'failed'
    }
    
    // Delay between scrapers
    await new Promise(resolve => setTimeout(resolve, 5000))
  }
  
  logger.info({ results }, 'All scrapers completed')
  
  // Exit with error if any failed
  if (Object.values(results).includes('failed')) {
    process.exit(1)
  }
}

// CLI interface
async function main(): Promise<void> {
  validateEnv()
  
  const args = process.argv.slice(2)
  const command = args[0]
  
  switch (command) {
    case '10times':
      await runScraper('10times')
      break
    
    case 'all':
    case undefined:
      await runAll()
      break
    
    default:
      logger.info('Usage: npm run start [10times|all]')
      logger.info('Available scrapers: ' + Object.keys(SCRAPERS).join(', '))
      process.exit(0)
  }
}

main().catch(error => {
  logger.fatal({ error }, 'Fatal error')
  process.exit(1)
})
