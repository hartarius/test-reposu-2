// Gemini AI Proxy Edge Function
// Handles: recommendations, natural language search, fair summaries
// Rate limited per user with usage tracking

import { createClient } from 'npm:@supabase/supabase-js@2'

const GEMINI_API_KEY = Deno.env.get('GEMINI_API_KEY')!
const SUPABASE_URL = Deno.env.get('SUPABASE_URL')!
const SUPABASE_SERVICE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!

// Rate limits
const RATE_LIMIT_ANONYMOUS = 10      // per hour
const RATE_LIMIT_AUTHENTICATED = 100 // per hour
const MAX_OUTPUT_TOKENS = 1024

// CORS headers
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
  'Access-Control-Allow-Headers': 'authorization, content-type, x-client-info',
}

interface GeminiRequest {
  action: 'recommend' | 'search' | 'summarize' | 'chat'
  prompt: string
  context?: Record<string, unknown>
  fairId?: number
}

interface GeminiResponse {
  result: string
  tokensUsed: number
  action: string
  cached?: boolean
}

// System prompts for different actions
const SYSTEM_PROMPTS: Record<string, string> = {
  recommend: `Sen deneyimli bir fuar danismanisin. Kullanicinin sektor tercihlerine, konumuna ve gecmis etkilesimlerine gore en uygun fuarlari oneriyorsun.

Gorevlerin:
1. Kullanicinin sektorunu ve ihtiyaclarini anla
2. Verilen fuar listesinden en uygun 3-5 fuari sec
3. Her oneri icin net bir gerekce sun
4. Match skoru ver (0-100)

Yanitini su JSON formatinda ver:
{
  "recommendations": [
    {
      "fairId": number,
      "reason": "string (2-3 cumle)",
      "matchScore": number (0-100),
      "highlights": ["string", "string"]
    }
  ],
  "explanation": "string (genel degerlendirme)"
}

ONEMLI: Sadece verilen fuar listesinden oner. Var olmayan fuar uydurma.`,

  search: `Sen bir fuar arama asistanisin. Kullanicinin dogal dildeki sorgusunu analiz edip yapilandirilmis arama kriterlerine donusturuyorsun.

Ornek sorgular:
- "Almanya'da Nisan ayinda tekstil fuarlari"
- "2026 yilinda Istanbul'da duzenlenen teknoloji etkinlikleri"
- "Asya'da gida sektoru fuarlari"

Yanitini su JSON formatinda ver:
{
  "filters": {
    "countries": ["DE"] veya null,
    "cities": ["Istanbul"] veya null,
    "categories": ["textile", "technology"] veya null,
    "dateRange": {
      "start": "2026-04-01" veya null,
      "end": "2026-04-30" veya null
    },
    "keywords": ["anahtar", "kelimeler"] veya []
  },
  "interpretation": "string (sorguyu nasil anladigin)",
  "suggestions": ["alternatif arama onerileri"]
}

ONEMLI: 
- Ulke kodlarini ISO 3166-1 alpha-2 formatinda ver (TR, DE, US vb.)
- Kategori slug'larini kullan (technology, textile, food vb.)
- Belirsiz alanlari null olarak birak, tahmin yapma`,

  summarize: `Sen bir fuar analisti sin. Verilen fuar bilgilerini kisa ve ozetliyorsun.

Ozetin su basliklari icermeli:
1. Fuarin Ana Odagi (1 cumle)
2. Hedef Kitle (kimler katilmali)
3. One Cikan Ozellikler (2-3 madde)
4. Ziyaret Onerileri (ne zaman gitmeli, nelere dikkat etmeli)

Yanitini su JSON formatinda ver:
{
  "summary": "string (2-3 cumle genel ozet)",
  "targetAudience": ["string", "string"],
  "highlights": ["string", "string", "string"],
  "tips": ["string", "string"],
  "sentiment": "positive" | "neutral" | "negative"
}

ONEMLI: Objektif ol, abartili ifadeler kullanma.`,

  chat: `Sen bir fuar danismanisin. Kullanicilarin fuar sektoru hakkindaki sorularini yanitliyorsun.

Uzmanlik alanlarin:
- Fuar planlama ve katilim stratejileri
- Sektor trendleri
- Ulke bazli fuar kulturleri
- Stand tasarimi ve pazarlama
- Networking tavsiyeleri

Yanitlarin kisa, net ve uygulanabilir olmali. Gerektiginde somut ornekler ver.

ONEMLI: 
- Spesifik fuar isimleri verirken dikkatli ol
- Fiyat bilgisi verme (degiskenlik gosterir)
- Guncel olmayan bilgi verme riski varsa uyar`
}

Deno.serve(async (req: Request): Promise<Response> => {
  // Handle CORS preflight
  if (req.method === 'OPTIONS') {
    return new Response(null, { headers: corsHeaders })
  }

  // Only allow POST
  if (req.method !== 'POST') {
    return new Response(
      JSON.stringify({ error: 'Method not allowed' }),
      { status: 405, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )
  }

  const startTime = Date.now()

  try {
    // Initialize Supabase client with service role
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_KEY)

    // 1. Authentication check
    const authHeader = req.headers.get('Authorization')
    let userId: string | null = null
    let rateLimit = RATE_LIMIT_ANONYMOUS

    if (authHeader) {
      const token = authHeader.replace('Bearer ', '')
      const { data: { user }, error } = await supabase.auth.getUser(token)
      
      if (!error && user) {
        userId = user.id
        rateLimit = RATE_LIMIT_AUTHENTICATED
      }
    }

    // 2. Rate limiting check
    const oneHourAgo = new Date(Date.now() - 3600000).toISOString()
    
    const { count, error: countError } = await supabase
      .from('api_usage')
      .select('*', { count: 'exact', head: true })
      .eq('endpoint', 'gemini')
      .gte('created_at', oneHourAgo)
      .eq('user_id', userId)

    if (countError) {
      console.error('Rate limit check error:', countError)
    }

    const currentUsage = count || 0
    if (currentUsage >= rateLimit) {
      const resetTime = new Date(Date.now() + 3600000).toISOString()
      return new Response(
        JSON.stringify({
          error: 'Rate limit exceeded',
          limit: rateLimit,
          used: currentUsage,
          resetAt: resetTime,
          retryAfterSeconds: 3600
        }),
        {
          status: 429,
          headers: {
            ...corsHeaders,
            'Content-Type': 'application/json',
            'X-RateLimit-Limit': rateLimit.toString(),
            'X-RateLimit-Remaining': '0',
            'X-RateLimit-Reset': resetTime,
            'Retry-After': '3600'
          }
        }
      )
    }

    // 3. Parse and validate request
    let body: GeminiRequest
    try {
      body = await req.json()
    } catch {
      return new Response(
        JSON.stringify({ error: 'Invalid JSON body' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    const { action, prompt, context, fairId } = body

    // Validate required fields
    if (!action || !prompt) {
      return new Response(
        JSON.stringify({ error: 'Missing required fields: action, prompt' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Validate action type
    if (!['recommend', 'search', 'summarize', 'chat'].includes(action)) {
      return new Response(
        JSON.stringify({ error: 'Invalid action. Must be: recommend, search, summarize, or chat' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Validate prompt length
    if (prompt.length > 2000) {
      return new Response(
        JSON.stringify({ error: 'Prompt too long. Maximum 2000 characters.' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // 4. Build context for AI
    let enrichedContext = context || {}

    // If summarizing a specific fair, fetch its data
    if (action === 'summarize' && fairId) {
      const { data: fair } = await supabase
        .from('fairs')
        .select('*')
        .eq('id', fairId)
        .single()

      if (fair) {
        enrichedContext = { ...enrichedContext, fair }
      }
    }

    // If recommending, fetch user preferences
    if (action === 'recommend' && userId) {
      const { data: profile } = await supabase
        .from('profiles')
        .select('preferred_categories, preferred_countries, preferred_cities')
        .eq('id', userId)
        .single()

      if (profile) {
        enrichedContext = { ...enrichedContext, userPreferences: profile }
      }

      // Also fetch user's favorites for better recommendations
      const { data: favorites } = await supabase
        .from('favorites')
        .select('fair_id')
        .eq('user_id', userId)
        .limit(20)

      if (favorites) {
        enrichedContext = { ...enrichedContext, favoriteIds: favorites.map(f => f.fair_id) }
      }
    }

    // 5. Prepare Gemini API request
    const systemPrompt = SYSTEM_PROMPTS[action]
    const fullPrompt = `${systemPrompt}

---
KULLANICI ISTEGI:
${prompt}

---
CONTEXT (varsa kullan):
${JSON.stringify(enrichedContext, null, 2)}`

    // 6. Call Gemini API
    const geminiResponse = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${GEMINI_API_KEY}`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          contents: [
            {
              role: 'user',
              parts: [{ text: fullPrompt }]
            }
          ],
          generationConfig: {
            maxOutputTokens: MAX_OUTPUT_TOKENS,
            temperature: action === 'search' ? 0.3 : 0.7, // Lower temp for search
            topP: 0.95,
            topK: 40,
          },
          safetySettings: [
            { category: 'HARM_CATEGORY_HARASSMENT', threshold: 'BLOCK_MEDIUM_AND_ABOVE' },
            { category: 'HARM_CATEGORY_HATE_SPEECH', threshold: 'BLOCK_MEDIUM_AND_ABOVE' },
            { category: 'HARM_CATEGORY_SEXUALLY_EXPLICIT', threshold: 'BLOCK_MEDIUM_AND_ABOVE' },
            { category: 'HARM_CATEGORY_DANGEROUS_CONTENT', threshold: 'BLOCK_MEDIUM_AND_ABOVE' },
          ]
        })
      }
    )

    if (!geminiResponse.ok) {
      const errorText = await geminiResponse.text()
      console.error('Gemini API error:', geminiResponse.status, errorText)
      
      // Check for quota exceeded
      if (geminiResponse.status === 429) {
        return new Response(
          JSON.stringify({ error: 'AI service temporarily unavailable. Please try again later.' }),
          { status: 503, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
        )
      }
      
      throw new Error(`Gemini API error: ${geminiResponse.status}`)
    }

    const geminiData = await geminiResponse.json()

    // Check for blocked content
    if (geminiData.candidates?.[0]?.finishReason === 'SAFETY') {
      return new Response(
        JSON.stringify({ error: 'Content blocked by safety filters. Please rephrase your request.' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    const generatedText = geminiData.candidates?.[0]?.content?.parts?.[0]?.text || ''
    const tokensUsed = geminiData.usageMetadata?.totalTokenCount || 0

    // 7. Log API usage
    await supabase.from('api_usage').insert({
      user_id: userId,
      endpoint: 'gemini',
      tokens_used: tokensUsed,
      request_metadata: {
        action,
        promptLength: prompt.length,
        responseLength: generatedText.length,
        durationMs: Date.now() - startTime
      }
    })

    // 8. Try to parse JSON response if applicable
    let parsedResult: unknown = generatedText
    if (['recommend', 'search', 'summarize'].includes(action)) {
      try {
        // Extract JSON from markdown code blocks if present
        const jsonMatch = generatedText.match(/```json\s*([\s\S]*?)\s*```/) ||
                         generatedText.match(/```\s*([\s\S]*?)\s*```/) ||
                         [null, generatedText]
        
        const jsonStr = jsonMatch[1] || generatedText
        parsedResult = JSON.parse(jsonStr.trim())
      } catch {
        // If JSON parsing fails, return raw text
        console.warn('Could not parse JSON response, returning raw text')
      }
    }

    // 9. Return response
    const response: GeminiResponse = {
      result: typeof parsedResult === 'string' ? parsedResult : JSON.stringify(parsedResult),
      tokensUsed,
      action,
    }

    // If we successfully parsed JSON, include it as parsed object
    if (typeof parsedResult !== 'string') {
      (response as Record<string, unknown>).parsed = parsedResult
    }

    return new Response(
      JSON.stringify(response),
      {
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json',
          'X-RateLimit-Limit': rateLimit.toString(),
          'X-RateLimit-Remaining': (rateLimit - currentUsage - 1).toString(),
          'X-Response-Time': `${Date.now() - startTime}ms`
        }
      }
    )

  } catch (error) {
    console.error('Edge function error:', error)
    
    return new Response(
      JSON.stringify({
        error: 'Internal server error',
        message: error instanceof Error ? error.message : 'Unknown error'
      }),
      {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' }
      }
    )
  }
})
