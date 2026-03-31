// Deduplication utilities
// Includes: fingerprint generation, fuzzy matching, content hashing

import { distance } from 'fastest-levenshtein'
import CryptoJS from 'crypto-js'

/**
 * Generate fingerprint for deduplication
 * Fingerprint = normalized(name + city + year)
 */
export function generateFingerprint(
  name: string,
  city: string,
  year: number
): string {
  const normalized = `${name}${city}${year}`
    .toLowerCase()
    .replace(/[^a-z0-9]/g, '')
  
  return normalized
}

/**
 * Calculate similarity score between two strings (0-100)
 * Uses Levenshtein distance normalized by string length
 */
export function similarityScore(a: string, b: string): number {
  if (!a || !b) return 0
  if (a === b) return 100
  
  const aNorm = a.toLowerCase().trim()
  const bNorm = b.toLowerCase().trim()
  
  if (aNorm === bNorm) return 100
  
  const maxLen = Math.max(aNorm.length, bNorm.length)
  if (maxLen === 0) return 100
  
  const dist = distance(aNorm, bNorm)
  const similarity = ((maxLen - dist) / maxLen) * 100
  
  return Math.round(similarity)
}

/**
 * Token-based similarity (better for reordered words)
 */
export function tokenSimilarity(a: string, b: string): number {
  if (!a || !b) return 0
  
  const tokensA = new Set(a.toLowerCase().split(/\s+/).filter(Boolean))
  const tokensB = new Set(b.toLowerCase().split(/\s+/).filter(Boolean))
  
  if (tokensA.size === 0 && tokensB.size === 0) return 100
  if (tokensA.size === 0 || tokensB.size === 0) return 0
  
  const intersection = new Set([...tokensA].filter(x => tokensB.has(x)))
  const union = new Set([...tokensA, ...tokensB])
  
  // Jaccard similarity
  return Math.round((intersection.size / union.size) * 100)
}

/**
 * Combined similarity using both Levenshtein and token-based
 */
export function combinedSimilarity(a: string, b: string): number {
  const levenshtein = similarityScore(a, b)
  const token = tokenSimilarity(a, b)
  
  // Weighted average: favor token similarity for fair names
  return Math.round(levenshtein * 0.4 + token * 0.6)
}

/**
 * Check if two fairs are likely duplicates
 */
export interface DuplicateCheckResult {
  isDuplicate: boolean
  score: number
  matchType: 'exact' | 'fuzzy' | 'none'
  details?: string
}

export function checkDuplicate(
  newFair: { name: string; city: string; startDate: string },
  existingFair: { name: string; city: string; startDate: string },
  threshold: number = 85
): DuplicateCheckResult {
  // Exact name match
  const nameNorm1 = newFair.name.toLowerCase().trim()
  const nameNorm2 = existingFair.name.toLowerCase().trim()
  
  if (nameNorm1 === nameNorm2) {
    // Check if same city
    if (newFair.city.toLowerCase() === existingFair.city.toLowerCase()) {
      return {
        isDuplicate: true,
        score: 100,
        matchType: 'exact',
        details: 'Exact name and city match'
      }
    }
    
    // Same name, different city - could be different editions
    // Check dates
    if (newFair.startDate === existingFair.startDate) {
      return {
        isDuplicate: true,
        score: 95,
        matchType: 'exact',
        details: 'Same name and date, different city'
      }
    }
  }
  
  // Fuzzy name match
  const nameScore = combinedSimilarity(newFair.name, existingFair.name)
  
  if (nameScore >= threshold) {
    // Check city
    const cityScore = similarityScore(newFair.city, existingFair.city)
    
    if (cityScore >= 80) {
      // Check date proximity
      const date1 = new Date(newFair.startDate)
      const date2 = new Date(existingFair.startDate)
      const daysDiff = Math.abs((date1.getTime() - date2.getTime()) / (1000 * 60 * 60 * 24))
      
      if (daysDiff <= 7) {
        return {
          isDuplicate: true,
          score: nameScore,
          matchType: 'fuzzy',
          details: `Name similarity: ${nameScore}%, City: ${cityScore}%, Date diff: ${daysDiff} days`
        }
      }
    }
  }
  
  return {
    isDuplicate: false,
    score: nameScore,
    matchType: 'none'
  }
}

/**
 * Generate content hash for change detection
 */
export function generateContentHash(content: Record<string, unknown>): string {
  // Sort keys for consistent hashing
  const sorted = Object.keys(content)
    .sort()
    .reduce((acc, key) => {
      acc[key] = content[key]
      return acc
    }, {} as Record<string, unknown>)
  
  const json = JSON.stringify(sorted)
  return CryptoJS.MD5(json).toString()
}

/**
 * Find best match in array of fairs
 */
export function findBestMatch(
  newFair: { name: string; city: string; startDate: string },
  existingFairs: Array<{ id: number; name: string; city: string; startDate: string }>,
  threshold: number = 85
): { match: typeof existingFairs[0] | null; score: number } {
  let bestMatch: typeof existingFairs[0] | null = null
  let bestScore = 0
  
  for (const existing of existingFairs) {
    const result = checkDuplicate(newFair, existing, threshold)
    
    if (result.isDuplicate && result.score > bestScore) {
      bestMatch = existing
      bestScore = result.score
    }
  }
  
  return { match: bestMatch, score: bestScore }
}
