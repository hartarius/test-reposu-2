import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import 'core_providers.dart';

/// Kategoriler provider (cached)
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final repository = ref.watch(referenceRepositoryProvider);
  return repository.getCategories();
});

/// Ülkeler provider (cached)
final countriesProvider = FutureProvider<List<Country>>((ref) async {
  final repository = ref.watch(referenceRepositoryProvider);
  return repository.getCountries();
});

/// Kıtaya göre ülkeler
final countriesByContinentProvider =
    FutureProvider.family<List<Country>, String>((ref, continent) async {
  final repository = ref.watch(referenceRepositoryProvider);
  return repository.getCountriesByContinent(continent);
});

/// Tek kategori lookup
final categoryBySlugProvider =
    FutureProvider.family<Category?, String>((ref, slug) async {
  final repository = ref.watch(referenceRepositoryProvider);
  return repository.getCategoryBySlug(slug);
});

/// Tek ülke lookup
final countryByCodeProvider =
    FutureProvider.family<Country?, String>((ref, code) async {
  final repository = ref.watch(referenceRepositoryProvider);
  return repository.getCountryByCode(code);
});
