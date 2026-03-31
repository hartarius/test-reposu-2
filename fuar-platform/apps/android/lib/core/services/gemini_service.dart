import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/models.dart';
import '../config/env_config.dart';

/// Gemini AI service (Direct client-side implementation)
/// Bu servis artik Google Generative AI paketini doğrudan kullanir.
/// Eger API Key yoksa fallback (veritabani) methodlarini calistirir.
class GeminiService {
  final SupabaseClient _client;
  GenerativeModel? _model;

  GeminiService(this._client) {
    if (EnvConfig.geminiApiKey.isNotEmpty) {
      _model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: EnvConfig.geminiApiKey,
      );
    }
  }

  /// Kullanıcı tercihlerine göre fuar önerileri al
  Future<AiRecommendation> getRecommendations({
    required List<String> preferredCategories,
    List<String>? preferredCountries,
    int limit = 10,
  }) async {
    if (_model == null) {
      return _fallbackRecommendations(
          preferredCategories, preferredCountries, limit);
    }

    try {
      // Once aday fuarlari cek
      var query = _client
          .from('fairs')
          .select('id, name, city, country_code, categories');
      if (preferredCategories.isNotEmpty) {
        query = query.containedBy('categories', preferredCategories);
      }
      if (preferredCountries != null && preferredCountries.isNotEmpty) {
        query = query.inFilter('country_code', preferredCountries);
      }
      query = query.gte('start_date', DateTime.now().toIso8601String());
      final results =
          await query.order('start_date', ascending: true).limit(limit * 3);

      final candidates = (results as List).map((e) => e).toList();
      if (candidates.isEmpty) {
        return _fallbackRecommendations(
            preferredCategories, preferredCountries, limit);
      }

      final prompt = '''
Sen profesyonel bir fuar danışmanısın. 
Kullanıcının tercih ettiği kategoriler: ${preferredCategories.join(', ')}
Tercih ettiği ülkeler: ${preferredCountries?.join(', ') ?? 'Farketmez'}

Aday Fuarlar:
${jsonEncode(candidates)}

Lütfen kullanıcının profiline en uygun maksimum $limit fuarı seç ve JSON olarak yanıtla. 
SADECE GEÇERLİ JSON DÖNDÜR!
Format:
{
  "fairIds": [secilen_fuar_idleri],
  "reasoning": "Bu fuarlar sizin X ve Y alanındaki ilgi alanlarınıza en uygun olanlardır...",
  "suggestedCategories": ["Kategori1", "Kategori2"]
}
''';

      final response = await _model!.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';
      return AiRecommendation.fromJson(_parseJson(text));
    } catch (e) {
      return _fallbackRecommendations(
          preferredCategories, preferredCountries, limit);
    }
  }

  /// Doğal dil ile fuar ara
  Future<AiSearchResult> searchWithNaturalLanguage(String query) async {
    if (_model == null) {
      return _fallbackSearch(query);
    }

    try {
      final prompt = '''
Sen profesyonel bir fuar arama asistanısın. Kullanıcının sorgusu: "$query"

Lütfen bu sorgudan şu filtreleri çıkar ve JSON olarak dön (SADECE JSON DÖN).
- countries: ülke isimlerini 2 harfli koda çevir (Örn: Türkiye -> TR, Almanya -> DE)
Format:
{
  "categories": ["Teknoloji", "İnşaat"],
  "countries": ["TR", "DE"],
  "cities": ["Istanbul"],
  "dateRange": "2026",
  "interpretation": "Anladığım kadarıyla ..."
}
Boş olanları [] veya null bırak.
''';

      final response = await _model!.generateContent([Content.text(prompt)]);
      final parsed = _parseJson(response.text ?? '');

      final filters = AiSearchFilters.fromJson(parsed);

      var dbQuery = _client.from('fairs').select(
          'id, name, city, country_code, categories, start_date, end_date');

      if (filters.countries.isNotEmpty) {
        dbQuery = dbQuery.inFilter('country_code', filters.countries);
      }

      if (filters.cities.isNotEmpty) {
        dbQuery = dbQuery.ilike('city', '%${filters.cities.first}%');
      }

      if (filters.categories.isNotEmpty) {
        dbQuery = dbQuery.contains('categories', [filters.categories.first]);
      }

      final results =
          await dbQuery.order('start_date', ascending: true).limit(20);
      final fairIds =
          (results as List).map<int>((f) => f['id'] as int).toList();

      return AiSearchResult(
        interpretation: parsed['interpretation'] ??
            _generateInterpretation(query, fairIds.length, {}),
        fairIds: fairIds,
        extractedFilters: filters,
      );
    } catch (e) {
      return _fallbackSearch(query);
    }
  }

  /// Fuar özeti al
  Future<AiSummary> getFairSummary({
    required int fairId,
    required String fairName,
    String? description,
    List<String>? categories,
  }) async {
    if (_model == null) {
      return _generateStaticSummary(fairName, description, categories);
    }

    try {
      final prompt = '''
Fuar Adı: $fairName
Kategoriler: ${categories?.join(', ')}
Açıklama: ${description ?? 'Yok'}

Bu fuar hakkında profesyonel, detaylı bir özet çıkar. SADECE GEÇERLİ JSON DÖN:
{
  "summary": "Fuarın genel amacı ve önemi...",
  "highlights": ["Önemli nokta 1", "Önemli nokta 2"],
  "targetAudience": ["Hedef kitle 1", "Hedef kitle 2"],
  "recommendation": "Katılımcılara özel tavsiye..."
}
''';

      final response = await _model!.generateContent([Content.text(prompt)]);
      return AiSummary.fromJson(_parseJson(response.text ?? ''));
    } catch (e) {
      return _generateStaticSummary(fairName, description, categories);
    }
  }

  /// AI ile sohbet (fuar danışmanı)
  Future<AiChatResponse> chat({
    required String message,
    List<Map<String, String>>? history,
    Map<String, dynamic>? context,
  }) async {
    if (_model == null) {
      return AiChatResponse(
        message:
            'AI asistanı şu an kullanılamıyor (API Key eksik). Lütfen arama özelliğini kullanın.',
        relatedFairIds: [],
      );
    }

    try {
      final prompt = '''
Sen "Fuar Platform" isimli uygulamanın yapay zeka asistanısın.
Kullanıcı mesajı: "$message"
Bağlam (Opsiyonel Fuar Detayları): ${jsonEncode(context ?? {})}

Lütfen kullanıcıya profesyonel, yardımcı bir cevap ver. SADECE JSON DÖN:
{
  "message": "Cevap metni",
  "relatedFairIds": [],
  "suggestedActions": ["Aksiyon 1"]
}
''';
      final response = await _model!.generateContent([Content.text(prompt)]);
      return AiChatResponse.fromJson(_parseJson(response.text ?? ''));
    } catch (e) {
      return AiChatResponse(
        message: 'Üzgünüm, şu anda AI ile bağlantı kurulamıyor.',
        relatedFairIds: [],
      );
    }
  }

  // Yardımcı JSON parse fonksiyonu
  Map<String, dynamic> _parseJson(String text) {
    try {
      final jsonStr =
          text.replaceAll('```json', '').replaceAll('```', '').trim();
      return jsonDecode(jsonStr);
    } catch (e) {
      return {};
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // FALLBACK METHODS
  // ═══════════════════════════════════════════════════════════════════════════

  Future<AiSearchResult> _fallbackSearch(String query) async {
    final normalizedQuery = query.toLowerCase().trim();
    final keywords = _extractKeywords(normalizedQuery);

    var dbQuery = _client.from('fairs').select(
        'id, name, city, country_code, categories, start_date, end_date');

    if (keywords['country'] != null)
      dbQuery = dbQuery.ilike('country_code', '%${keywords['country']}%');
    if (keywords['city'] != null)
      dbQuery = dbQuery.ilike('city', '%${keywords['city']}%');
    if (keywords['category'] != null)
      dbQuery = dbQuery.contains('categories', [keywords['category']]);
    if (keywords['name'] != null)
      dbQuery = dbQuery.ilike('name', '%${keywords['name']}%');

    if (keywords['month'] != null) {
      final monthNum = _getMonthNumber(keywords['month']!);
      if (monthNum != null) {
        final year = keywords['year'] ?? DateTime.now().year.toString();
        final startDate = DateTime(int.parse(year), monthNum, 1);
        final endDate = DateTime(int.parse(year), monthNum + 1, 0);
        dbQuery = dbQuery
            .gte('start_date', startDate.toIso8601String())
            .lte('start_date', endDate.toIso8601String());
      }
    }

    final results =
        await dbQuery.order('start_date', ascending: true).limit(20);
    final fairIds = (results as List).map<int>((f) => f['id'] as int).toList();

    final interpretation =
        _generateInterpretation(normalizedQuery, fairIds.length, keywords);

    return AiSearchResult(
      interpretation: interpretation,
      fairIds: fairIds,
      extractedFilters: AiSearchFilters(
        categories: keywords['category'] != null ? [keywords['category']!] : [],
        countries: keywords['country'] != null ? [keywords['country']!] : [],
        cities: keywords['city'] != null ? [keywords['city']!] : [],
        dateRange: keywords['month'] != null || keywords['year'] != null
            ? '${keywords['month'] ?? ''} ${keywords['year'] ?? ''}'.trim()
            : null,
      ),
    );
  }

  Map<String, String?> _extractKeywords(String query) {
    final keywords = <String, String?>{
      'country': null,
      'city': null,
      'category': null,
      'month': null,
      'year': null,
      'name': null
    };

    final countryMap = {
      'almanya': 'DE',
      'germany': 'DE',
      'türkiye': 'TR',
      'turkey': 'TR',
      'fransa': 'FR',
      'abd': 'US',
      'amerika': 'US'
    };
    for (final entry in countryMap.entries) {
      if (query.contains(entry.key)) {
        keywords['country'] = entry.value;
        break;
      }
    }

    final cities = [
      'istanbul',
      'ankara',
      'izmir',
      'münchen',
      'munich',
      'berlin',
      'paris',
      'london',
      'new york'
    ];
    for (final city in cities) {
      if (query.contains(city)) {
        keywords['city'] = city;
        break;
      }
    }

    final categoryMap = {
      'teknoloji': 'Teknoloji',
      'tech': 'Teknoloji',
      'tekstil': 'Tekstil',
      'otomotiv': 'Otomotiv',
      'gıda': 'Gıda',
      'inşaat': 'İnşaat',
      'sağlık': 'Sağlık',
      'medikal': 'Sağlık',
      'enerji': 'Enerji'
    };
    for (final entry in categoryMap.entries) {
      if (query.contains(entry.key)) {
        keywords['category'] = entry.value;
        break;
      }
    }

    final monthMap = {
      'ocak': 1,
      'jan': 1,
      'şubat': 2,
      'mart': 3,
      'nisan': 4,
      'mayıs': 5,
      'haziran': 6,
      'temmuz': 7,
      'ağustos': 8,
      'eylül': 9,
      'ekim': 10,
      'kasım': 11,
      'aralık': 12
    };
    for (final entry in monthMap.entries) {
      if (query.contains(entry.key)) {
        keywords['month'] = entry.key;
        break;
      }
    }

    final yearRegex = RegExp(r'20\d{2}');
    final yearMatch = yearRegex.firstMatch(query);
    if (yearMatch != null) {
      keywords['year'] = yearMatch.group(0);
    }

    return keywords;
  }

  int? _getMonthNumber(String month) {
    final monthMap = {
      'ocak': 1,
      'january': 1,
      'jan': 1,
      'şubat': 2,
      'february': 2,
      'feb': 2,
      'mart': 3,
      'march': 3,
      'mar': 3,
      'nisan': 4,
      'april': 4,
      'apr': 4,
      'mayıs': 5,
      'may': 5,
      'haziran': 6,
      'june': 6,
      'jun': 6,
      'temmuz': 7,
      'july': 7,
      'jul': 7,
      'ağustos': 8,
      'august': 8,
      'aug': 8,
      'eylül': 9,
      'september': 9,
      'sep': 9,
      'ekim': 10,
      'october': 10,
      'oct': 10,
      'kasım': 11,
      'november': 11,
      'nov': 11,
      'aralık': 12,
      'december': 12,
      'dec': 12
    };
    return monthMap[month.toLowerCase()];
  }

  String _generateInterpretation(
      String query, int resultCount, Map<String, String?> keywords) {
    return '"$query" araması için $resultCount fuar bulundu.';
  }

  Future<AiRecommendation> _fallbackRecommendations(
      List<String> categories, List<String>? countries, int limit) async {
    var query = _client.from('fairs').select('id');
    if (categories.isNotEmpty)
      query = query.containedBy('categories', categories);
    if (countries != null && countries.isNotEmpty)
      query = query.inFilter('country_code', countries);

    query = query.gte('start_date', DateTime.now().toIso8601String());
    final results =
        await query.order('start_date', ascending: true).limit(limit);
    final fairIds = (results as List).map<int>((f) => f['id'] as int).toList();

    return AiRecommendation(
        fairIds: fairIds,
        reasoning:
            'Tercih ettiğiniz kategorilere göre ${fairIds.length} fuar önerisi hazırlandı.');
  }

  AiSummary _generateStaticSummary(
      String fairName, String? description, List<String>? categories) {
    return AiSummary(
      summary: description ??
          '$fairName, sektöründe lider firmaları bir araya getiren bir fuardır.',
      highlights: ['Sektör liderleriyle buluşma', 'Yeni ürün tanıtımları'],
      targetAudience: ['Sektör profesyonelleri', 'Yatırımcılar'],
      recommendation: 'B2B görüşmelerinizi önceden planlamanızı öneririz.',
    );
  }
}

class GeminiException implements Exception {
  final String message;
  final int statusCode;
  GeminiException({required this.message, required this.statusCode});

  bool get isRateLimited => statusCode == 429;
  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => 'GeminiException($statusCode): $message';
}
