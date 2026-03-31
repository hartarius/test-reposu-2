// Utility functions for fair data processing
// Includes: slug generation, date parsing, location parsing, country codes

import slugify from 'slugify'
import { getCode, getName } from 'country-list'
import { parse, format, isValid } from 'date-fns'
import { tr, enUS } from 'date-fns/locale'

// Country code mapping for common variations
const COUNTRY_ALIASES: Record<string, string> = {
  'usa': 'US',
  'united states': 'US',
  'united states of america': 'US',
  'uk': 'GB',
  'united kingdom': 'GB',
  'england': 'GB',
  'uae': 'AE',
  'emirates': 'AE',
  'turkiye': 'TR',
  'turkey': 'TR',
  'deutschland': 'DE',
  'germany': 'DE',
  'prc': 'CN',
  'china': 'CN',
  'republic of korea': 'KR',
  'south korea': 'KR',
  'korea': 'KR',
  'holland': 'NL',
  'netherlands': 'NL',
  'russia': 'RU',
  'russian federation': 'RU',
}

// Turkish month names for parsing
const TR_MONTHS: Record<string, number> = {
  'ocak': 0, 'subat': 1, 'şubat': 1, 'mart': 2,
  'nisan': 3, 'mayıs': 4, 'mayis': 4, 'haziran': 5,
  'temmuz': 6, 'agustos': 7, 'ağustos': 7, 'eylul': 8, 'eylül': 8,
  'ekim': 9, 'kasim': 10, 'kasım': 10, 'aralik': 11, 'aralık': 11
}

/**
 * Generate URL-safe slug from fair name
 */
export function generateSlug(name: string, existingSlugs?: Set<string>): string {
  let baseSlug = slugify(name, {
    lower: true,
    strict: true,
    locale: 'tr',
    trim: true
  })
  
  // Remove common suffixes
  baseSlug = baseSlug
    .replace(/-fair$/, '')
    .replace(/-exhibition$/, '')
    .replace(/-expo$/, '')
    .replace(/-trade-show$/, '')
  
  if (!existingSlugs) return baseSlug
  
  let slug = baseSlug
  let counter = 1
  
  while (existingSlugs.has(slug)) {
    slug = `${baseSlug}-${counter}`
    counter++
  }
  
  return slug
}

/**
 * Parse country name to ISO 3166-1 alpha-2 code
 */
export function getCountryCode(country: string): string | null {
  if (!country) return null
  
  const normalized = country.toLowerCase().trim()
  
  // Check aliases first
  if (COUNTRY_ALIASES[normalized]) {
    return COUNTRY_ALIASES[normalized]
  }
  
  // Try direct code lookup
  const code = getCode(country)
  if (code) return code
  
  // Try partial match
  for (const [alias, isoCode] of Object.entries(COUNTRY_ALIASES)) {
    if (normalized.includes(alias) || alias.includes(normalized)) {
      return isoCode
    }
  }
  
  return null
}

/**
 * Get country name from code
 */
export function getCountryName(code: string): string | null {
  return getName(code) || null
}

/**
 * Parse location string into city and country
 * Examples: "Istanbul, Turkey" -> { city: "Istanbul", country: "TR" }
 */
export function parseLocation(location: string): { city: string; country: string | null } {
  if (!location) return { city: '', country: null }
  
  // Common patterns
  const parts = location.split(/[,\-–|]/).map(p => p.trim()).filter(Boolean)
  
  if (parts.length === 0) {
    return { city: location.trim(), country: null }
  }
  
  if (parts.length === 1) {
    // Could be just city or just country
    const countryCode = getCountryCode(parts[0])
    if (countryCode) {
      return { city: '', country: countryCode }
    }
    return { city: parts[0], country: null }
  }
  
  // Try last part as country
  const lastPart = parts[parts.length - 1]
  const countryCode = getCountryCode(lastPart)
  
  if (countryCode) {
    const city = parts.slice(0, -1).join(', ')
    return { city, country: countryCode }
  }
  
  // If no country found, first part is city
  return { city: parts[0], country: null }
}

/**
 * Parse various date formats
 */
export function parseDate(dateStr: string): Date | null {
  if (!dateStr) return null
  
  const cleaned = dateStr.trim()
    .replace(/\s+/g, ' ')
    .replace(/[–—]/g, '-')
  
  // Try common formats
  const formats = [
    'yyyy-MM-dd',
    'dd/MM/yyyy',
    'MM/dd/yyyy',
    'dd-MM-yyyy',
    'dd MMM yyyy',
    'MMM dd, yyyy',
    'MMMM dd, yyyy',
    'd MMMM yyyy',
    'dd MMMM yyyy',
  ]
  
  for (const fmt of formats) {
    try {
      const parsed = parse(cleaned, fmt, new Date(), { locale: enUS })
      if (isValid(parsed)) return parsed
    } catch {
      // Continue to next format
    }
  }
  
  // Try Turkish months
  const trMonthMatch = cleaned.match(/(\d{1,2})\s+(\w+)\s+(\d{4})/i)
  if (trMonthMatch) {
    const day = parseInt(trMonthMatch[1])
    const monthName = trMonthMatch[2].toLowerCase()
    const year = parseInt(trMonthMatch[3])
    
    if (TR_MONTHS[monthName] !== undefined) {
      return new Date(year, TR_MONTHS[monthName], day)
    }
  }
  
  // Fallback to native Date parsing
  const fallback = new Date(cleaned)
  if (isValid(fallback)) return fallback
  
  return null
}

/**
 * Parse date range string
 * Examples: 
 * - "15-18 March 2026" -> { start: Date, end: Date }
 * - "March 15-18, 2026" -> { start: Date, end: Date }
 */
export function parseDateRange(dateStr: string): { startDate: string | null; endDate: string | null } {
  if (!dateStr) return { startDate: null, endDate: null }
  
  const cleaned = dateStr.trim()
    .replace(/\s+/g, ' ')
    .replace(/[–—]/g, '-')
  
  // Pattern: "15-18 March 2026" or "15 - 18 March 2026"
  const pattern1 = cleaned.match(/(\d{1,2})\s*-\s*(\d{1,2})\s+(\w+)\s+(\d{4})/i)
  if (pattern1) {
    const [, startDay, endDay, month, year] = pattern1
    const startDate = parseDate(`${startDay} ${month} ${year}`)
    const endDate = parseDate(`${endDay} ${month} ${year}`)
    
    if (startDate && endDate) {
      return {
        startDate: format(startDate, 'yyyy-MM-dd'),
        endDate: format(endDate, 'yyyy-MM-dd')
      }
    }
  }
  
  // Pattern: "March 15-18, 2026"
  const pattern2 = cleaned.match(/(\w+)\s+(\d{1,2})\s*-\s*(\d{1,2}),?\s+(\d{4})/i)
  if (pattern2) {
    const [, month, startDay, endDay, year] = pattern2
    const startDate = parseDate(`${month} ${startDay}, ${year}`)
    const endDate = parseDate(`${month} ${endDay}, ${year}`)
    
    if (startDate && endDate) {
      return {
        startDate: format(startDate, 'yyyy-MM-dd'),
        endDate: format(endDate, 'yyyy-MM-dd')
      }
    }
  }
  
  // Pattern: "15 March - 18 March 2026"
  const pattern3 = cleaned.match(/(\d{1,2})\s+(\w+)\s*-\s*(\d{1,2})\s+(\w+)\s+(\d{4})/i)
  if (pattern3) {
    const [, startDay, startMonth, endDay, endMonth, year] = pattern3
    const startDate = parseDate(`${startDay} ${startMonth} ${year}`)
    const endDate = parseDate(`${endDay} ${endMonth} ${year}`)
    
    if (startDate && endDate) {
      return {
        startDate: format(startDate, 'yyyy-MM-dd'),
        endDate: format(endDate, 'yyyy-MM-dd')
      }
    }
  }
  
  // Single date
  const singleDate = parseDate(cleaned)
  if (singleDate) {
    const formatted = format(singleDate, 'yyyy-MM-dd')
    return { startDate: formatted, endDate: formatted }
  }
  
  return { startDate: null, endDate: null }
}

/**
 * Extract source ID from URL
 */
export function extractSourceId(url: string, source: string): string {
  try {
    const urlObj = new URL(url)
    const pathname = urlObj.pathname
    
    switch (source) {
      case '10times':
        // /event/fair-name-123456
        const match10times = pathname.match(/\/event\/[\w-]+-(\d+)/) ||
                            pathname.match(/\/[\w-]+-e(\d+)/)
        return match10times ? match10times[1] : pathname.replace(/\//g, '-')
      
      case 'eventseye':
        // /fairs/fair-name.html
        const matchEventseye = pathname.match(/\/fairs\/([\w-]+)\.html/)
        return matchEventseye ? matchEventseye[1] : pathname.replace(/\//g, '-')
      
      default:
        // Use pathname as fallback
        return pathname.replace(/^\/+|\/+$/g, '').replace(/\//g, '-')
    }
  } catch {
    // If URL parsing fails, create hash
    return Buffer.from(url).toString('base64').slice(0, 32)
  }
}

/**
 * Normalize category names
 */
export function normalizeCategory(category: string): string {
  const mapping: Record<string, string> = {
    'tech': 'technology',
    'it': 'technology',
    'software': 'technology',
    'hardware': 'technology',
    'fashion': 'textile',
    'apparel': 'textile',
    'clothing': 'textile',
    'garment': 'textile',
    'f&b': 'food',
    'beverage': 'food',
    'hospitality': 'food',
    'auto': 'automotive',
    'vehicle': 'automotive',
    'medical': 'healthcare',
    'pharma': 'healthcare',
    'pharmaceutical': 'healthcare',
    'building': 'construction',
    'architecture': 'construction',
    'real estate': 'construction',
    'farming': 'agriculture',
    'agri': 'agriculture',
    'renewable': 'energy',
    'environment': 'energy',
    'travel': 'tourism',
    'hotel': 'tourism',
    'interior': 'furniture',
    'home': 'furniture',
    'machine': 'machinery',
    'industrial': 'machinery',
    'cosmetic': 'beauty',
    'personal care': 'beauty',
    'consumer electronics': 'electronics',
    'iot': 'electronics',
    'transport': 'logistics',
    'shipping': 'logistics',
    'school': 'education',
    'training': 'education',
    'defense': 'security',
    'military': 'security',
    'watch': 'jewelry',
    'accessories': 'jewelry',
    'rubber': 'plastics',
    'polymer': 'plastics',
    'publishing': 'printing',
    'media': 'printing',
  }
  
  const normalized = category.toLowerCase().trim()
  return mapping[normalized] || normalized.replace(/[^a-z0-9]/g, '')
}
