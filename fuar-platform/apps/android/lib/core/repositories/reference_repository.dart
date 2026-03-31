import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

/// Kategori ve ülke referans verileri repository
class ReferenceRepository {
  final SupabaseClient _client;
  
  // Cache (referans veriler sık değişmez)
  List<Category>? _categoriesCache;
  List<Country>? _countriesCache;
  
  ReferenceRepository(this._client);
  
  /// Tüm kategorileri getir
  Future<List<Category>> getCategories({bool forceRefresh = false}) async {
    if (_categoriesCache != null && !forceRefresh) {
      return _categoriesCache!;
    }
    
    final response = await _client
        .from('categories')
        .select()
        .order('name_en');
    
    _categoriesCache = (response as List)
        .map((json) => Category.fromJson(_mapCategoryJson(json)))
        .toList();
    
    return _categoriesCache!;
  }
  
  /// Tüm ülkeleri getir
  Future<List<Country>> getCountries({bool forceRefresh = false}) async {
    if (_countriesCache != null && !forceRefresh) {
      return _countriesCache!;
    }
    
    final response = await _client
        .from('countries')
        .select()
        .order('name_en');
    
    _countriesCache = (response as List)
        .map((json) => Country.fromJson(_mapCountryJson(json)))
        .toList();
    
    return _countriesCache!;
  }
  
  /// Kategori slug'dan category bul
  Future<Category?> getCategoryBySlug(String slug) async {
    final categories = await getCategories();
    try {
      return categories.firstWhere((c) => c.slug == slug);
    } catch (_) {
      return null;
    }
  }
  
  /// Ülke kodu'ndan country bul
  Future<Country?> getCountryByCode(String code) async {
    final countries = await getCountries();
    try {
      return countries.firstWhere((c) => c.code == code);
    } catch (_) {
      return null;
    }
  }
  
  /// Kıtaya göre ülkeleri filtrele
  Future<List<Country>> getCountriesByContinent(String continent) async {
    final countries = await getCountries();
    return countries.where((c) => c.continent == continent).toList();
  }
  
  /// Cache temizle
  void clearCache() {
    _categoriesCache = null;
    _countriesCache = null;
  }
  
  // Helper: Map database columns to Dart fields
  Map<String, dynamic> _mapCategoryJson(Map<String, dynamic> json) {
    return {
      'id': json['id'],
      'slug': json['slug'],
      'nameEn': json['name_en'],
      'nameTr': json['name_tr'],
      'parentId': json['parent_id'],
      'icon': json['icon'],
    };
  }
  
  Map<String, dynamic> _mapCountryJson(Map<String, dynamic> json) {
    return {
      'code': json['code'],
      'nameEn': json['name_en'],
      'nameTr': json['name_tr'],
      'continent': json['continent'],
    };
  }
}
