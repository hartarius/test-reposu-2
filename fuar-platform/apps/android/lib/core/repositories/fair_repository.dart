import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

/// Fuar veritabanı işlemleri
class FairRepository {
  final SupabaseClient _client;

  FairRepository(this._client);

  /// Fuarları listele (pagination + filters)
  Future<FairListResponse> getFairs({
    FairFilters? filters,
    int page = 1,
    int pageSize = 20,
  }) async {
    final offset = (page - 1) * pageSize;
    final f = filters ?? const FairFilters();

    // Build query dynamically
    var queryBuilder = _client.from('fairs').select('*');

    // Apply filters using chaining
    if (f.query != null && f.query!.isNotEmpty) {
      queryBuilder = queryBuilder.ilike('name', '%${f.query}%');
    }

    if (f.categories.isNotEmpty) {
      queryBuilder = queryBuilder.overlaps('categories', f.categories);
    }

    if (f.countries.isNotEmpty) {
      queryBuilder = queryBuilder.inFilter('country_code', f.countries);
    }

    if (f.cities.isNotEmpty) {
      queryBuilder = queryBuilder.inFilter('city', f.cities);
    }

    if (f.startDateFrom != null) {
      queryBuilder =
          queryBuilder.gte('start_date', f.startDateFrom!.toIso8601String());
    }

    if (f.startDateTo != null) {
      queryBuilder =
          queryBuilder.lte('start_date', f.startDateTo!.toIso8601String());
    }

    if (f.statuses.isNotEmpty) {
      queryBuilder = queryBuilder.inFilter('status', f.statuses);
    }

    // Get total count first
    final countResponse = await _client.from('fairs').select('id').count();
    final count = countResponse.count;

    // Execute query with sorting and pagination
    final response = await queryBuilder
        .order(_mapSortField(f.sortBy), ascending: f.ascending)
        .range(offset, offset + pageSize - 1);

    final fairs = (response as List)
        .map(
            (json) => Fair.fromJson(_mapFairJson(json as Map<String, dynamic>)))
        .toList();

    return FairListResponse(
      fairs: fairs,
      total: count,
      page: page,
      pageSize: pageSize,
      hasMore: offset + fairs.length < count,
    );
  }

  /// Tek fuar detayı
  Future<Fair?> getFairById(int id) async {
    final response =
        await _client.from('fairs').select().eq('id', id).maybeSingle();

    if (response == null) return null;
    return Fair.fromJson(_mapFairJson(response));
  }

  /// Slug ile fuar bul
  Future<Fair?> getFairBySlug(String slug) async {
    final response =
        await _client.from('fairs').select().eq('slug', slug).maybeSingle();

    if (response == null) return null;
    return Fair.fromJson(_mapFairJson(response));
  }

  /// Yaklaşan fuarlar (next 30 days)
  Future<List<Fair>> getUpcomingFairs({int limit = 10}) async {
    final now = DateTime.now();
    final thirtyDaysLater = now.add(const Duration(days: 30));

    final response = await _client
        .from('fairs')
        .select()
        .gte('start_date', now.toIso8601String())
        .lte('start_date', thirtyDaysLater.toIso8601String())
        .order('start_date')
        .limit(limit);

    return (response as List)
        .map(
            (json) => Fair.fromJson(_mapFairJson(json as Map<String, dynamic>)))
        .toList();
  }

  /// Popüler kategorilerdeki fuarlar
  Future<List<Fair>> getFairsByCategory(String category,
      {int limit = 10}) async {
    final response = await _client
        .from('fairs')
        .select()
        .contains('categories', [category])
        .gte('start_date', DateTime.now().toIso8601String())
        .order('start_date')
        .limit(limit);

    return (response as List)
        .map(
            (json) => Fair.fromJson(_mapFairJson(json as Map<String, dynamic>)))
        .toList();
  }

  /// Ülkeye göre fuarlar
  Future<List<Fair>> getFairsByCountry(String countryCode,
      {int limit = 20}) async {
    final response = await _client
        .from('fairs')
        .select()
        .eq('country_code', countryCode)
        .gte('start_date', DateTime.now().toIso8601String())
        .order('start_date')
        .limit(limit);

    return (response as List)
        .map(
            (json) => Fair.fromJson(_mapFairJson(json as Map<String, dynamic>)))
        .toList();
  }

  /// Basit arama
  Future<List<Fair>> searchFairs(String query, {int limit = 20}) async {
    final response = await _client
        .from('fairs')
        .select()
        .ilike('name', '%$query%')
        .order('start_date')
        .limit(limit);

    return (response as List)
        .map(
            (json) => Fair.fromJson(_mapFairJson(json as Map<String, dynamic>)))
        .toList();
  }

  /// ID listesiyle fuarları getir (AI sonuçları için)
  Future<List<Fair>> getFairsByIds(List<int> ids) async {
    if (ids.isEmpty) return [];

    final response = await _client.from('fairs').select().inFilter('id', ids);

    final fairs = (response as List)
        .map(
            (json) => Fair.fromJson(_mapFairJson(json as Map<String, dynamic>)))
        .toList();

    // Preserve order from ids list
    final fairMap = {for (var fair in fairs) fair.id: fair};
    return ids
        .where((id) => fairMap.containsKey(id))
        .map((id) => fairMap[id]!)
        .toList();
  }

  // Helper: Map database column names to Dart field names
  Map<String, dynamic> _mapFairJson(Map<String, dynamic> json) {
    return {
      'id': json['id'],
      'name': json['name'],
      'slug': json['slug'],
      'description': json['description'],
      'startDate': json['start_date'],
      'endDate': json['end_date'],
      'countryCode': json['country_code'],
      'city': json['city'],
      'venue': json['venue'],
      'address': json['address'],
      'latitude': json['latitude'],
      'longitude': json['longitude'],
      'categories': json['categories'] ?? [],
      'aiSummary': json['ai_summary'],
      'aiKeywords': json['ai_keywords'] ?? [],
      'websiteUrl': json['website_url'],
      'logoUrl': json['logo_url'],
      'source': json['source'],
      'sourceId': json['source_id'],
      'sourceUrl': json['source_url'],
      'status': json['status'],
      'isVerified': json['is_verified'],
      'createdAt': json['created_at'],
      'updatedAt': json['updated_at'],
    };
  }

  // Helper: Map sort field to database column
  String _mapSortField(String field) {
    return switch (field) {
      'startDate' || 'start_date' => 'start_date',
      'endDate' || 'end_date' => 'end_date',
      'name' => 'name',
      'createdAt' || 'created_at' => 'created_at',
      'updatedAt' || 'updated_at' => 'updated_at',
      _ => 'start_date',
    };
  }
}
