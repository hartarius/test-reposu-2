import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import 'core_providers.dart';
import 'auth_providers.dart';

/// Favori ID'leri set olarak (hızlı lookup için)
final favoriteIdsProvider = FutureProvider<Set<int>>((ref) async {
  final isAuthenticated = ref.watch(isAuthenticatedProvider);
  if (!isAuthenticated) return {};
  
  final repository = ref.watch(favoriteRepositoryProvider);
  return repository.getFavoriteIds();
});

/// Favori fuarlar listesi
final favoriteFairsProvider = FutureProvider<List<Fair>>((ref) async {
  final isAuthenticated = ref.watch(isAuthenticatedProvider);
  if (!isAuthenticated) return [];
  
  final repository = ref.watch(favoriteRepositoryProvider);
  return repository.getFavorites();
});

/// Favori toggle notifier
class FavoriteNotifier extends Notifier<Set<int>> {
  @override
  Set<int> build() {
    // Initial load
    _loadFavorites();
    return {};
  }
  
  FavoriteRepository get _repository => ref.read(favoriteRepositoryProvider);
  
  Future<void> _loadFavorites() async {
    final isAuthenticated = ref.read(isAuthenticatedProvider);
    if (!isAuthenticated) return;
    
    try {
      final ids = await _repository.getFavoriteIds();
      state = ids;
    } catch (_) {
      // Ignore errors on initial load
    }
  }
  
  bool isFavorite(int fairId) => state.contains(fairId);
  
  Future<void> toggle(int fairId) async {
    final isAuthenticated = ref.read(isAuthenticatedProvider);
    if (!isAuthenticated) {
      throw Exception('Favorilere eklemek için giriş yapmalısınız');
    }
    
    final wasFavorite = state.contains(fairId);
    
    // Optimistic update
    if (wasFavorite) {
      state = {...state}..remove(fairId);
    } else {
      state = {...state, fairId};
    }
    
    try {
      await _repository.toggleFavorite(fairId);
      // Refresh favorites list
      ref.invalidate(favoriteFairsProvider);
    } catch (e) {
      // Rollback on error
      if (wasFavorite) {
        state = {...state, fairId};
      } else {
        state = {...state}..remove(fairId);
      }
      rethrow;
    }
  }
  
  Future<void> addWithNotes(int fairId, String notes) async {
    final isAuthenticated = ref.read(isAuthenticatedProvider);
    if (!isAuthenticated) {
      throw Exception('Favorilere eklemek için giriş yapmalısınız');
    }
    
    await _repository.addFavorite(fairId, notes: notes);
    state = {...state, fairId};
    ref.invalidate(favoriteFairsProvider);
  }
  
  Future<void> updateNotes(int fairId, String notes) async {
    await _repository.updateFavoriteNotes(fairId, notes);
    ref.invalidate(favoriteFairsProvider);
  }
  
  Future<void> refresh() async {
    await _loadFavorites();
    ref.invalidate(favoriteFairsProvider);
  }
}

final favoriteNotifierProvider = NotifierProvider<FavoriteNotifier, Set<int>>(() {
  return FavoriteNotifier();
});
