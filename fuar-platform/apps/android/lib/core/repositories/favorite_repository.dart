import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

/// Favori işlemleri repository
class FavoriteRepository {
  final SupabaseClient _client;
  
  FavoriteRepository(this._client);
  
  /// Kullanıcının tüm favorilerini getir
  Future<List<Fair>> getFavorites() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];
    
    final response = await _client
        .from('favorites')
        .select('fair_id, notes, created_at, fairs(*)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    
    return (response as List).map((json) {
      final fairJson = json['fairs'] as Map<String, dynamic>;
      return Fair.fromJson(_mapFairJson(fairJson)).copyWith(isFavorite: true);
    }).toList();
  }
  
  /// Favori fuar ID'lerini getir (hızlı kontrol için)
  Future<Set<int>> getFavoriteIds() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return {};
    
    final response = await _client
        .from('favorites')
        .select('fair_id')
        .eq('user_id', userId);
    
    return (response as List)
        .map((json) => json['fair_id'] as int)
        .toSet();
  }
  
  /// Favoriye ekle
  Future<void> addFavorite(int fairId, {String? notes}) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');
    
    await _client.from('favorites').upsert({
      'user_id': userId,
      'fair_id': fairId,
      'notes': notes,
    });
  }
  
  /// Favoriden çıkar
  Future<void> removeFavorite(int fairId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');
    
    await _client
        .from('favorites')
        .delete()
        .eq('user_id', userId)
        .eq('fair_id', fairId);
  }
  
  /// Favori durumunu değiştir (toggle)
  Future<bool> toggleFavorite(int fairId) async {
    final ids = await getFavoriteIds();
    
    if (ids.contains(fairId)) {
      await removeFavorite(fairId);
      return false;
    } else {
      await addFavorite(fairId);
      return true;
    }
  }
  
  /// Favori notu güncelle
  Future<void> updateFavoriteNotes(int fairId, String notes) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');
    
    await _client
        .from('favorites')
        .update({'notes': notes})
        .eq('user_id', userId)
        .eq('fair_id', fairId);
  }
  
  // Helper: Map database columns to Dart fields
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
}
