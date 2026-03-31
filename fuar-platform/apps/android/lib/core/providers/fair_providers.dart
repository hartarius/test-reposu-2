import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import 'core_providers.dart';

/// Yaklaşan fuarlar provider (ana sayfa)
final upcomingFairsProvider = FutureProvider<List<Fair>>((ref) async {
  final repository = ref.watch(fairRepositoryProvider);
  return repository.getUpcomingFairs(limit: 10);
});

/// Fuar listesi state
class FairListState {
  final List<Fair> fairs;
  final bool isLoading;
  final bool hasMore;
  final int page;
  final FairFilters filters;
  final String? error;

  const FairListState({
    this.fairs = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.page = 1,
    this.filters = const FairFilters(),
    this.error,
  });

  FairListState copyWith({
    List<Fair>? fairs,
    bool? isLoading,
    bool? hasMore,
    int? page,
    FairFilters? filters,
    String? error,
  }) {
    return FairListState(
      fairs: fairs ?? this.fairs,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
      filters: filters ?? this.filters,
      error: error,
    );
  }
}

/// Fuar listesi notifier (pagination + filtering)
class FairListNotifier extends Notifier<FairListState> {
  static const int _pageSize = 20;

  @override
  FairListState build() {
    return const FairListState();
  }

  FairRepository get _repository => ref.read(fairRepositoryProvider);

  /// İlk yükleme
  Future<void> loadFairs({FairFilters? filters}) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      filters: filters ?? state.filters,
      page: 1,
      fairs: [],
    );

    try {
      final response = await _repository.getFairs(
        filters: state.filters,
        page: 1,
        pageSize: _pageSize,
      );

      state = state.copyWith(
        fairs: response.fairs,
        hasMore: response.hasMore,
        isLoading: false,
        page: 1,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Sonraki sayfa
  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;

    state = state.copyWith(isLoading: true);

    try {
      final nextPage = state.page + 1;
      final response = await _repository.getFairs(
        filters: state.filters,
        page: nextPage,
        pageSize: _pageSize,
      );

      state = state.copyWith(
        fairs: [...state.fairs, ...response.fairs],
        hasMore: response.hasMore,
        isLoading: false,
        page: nextPage,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Filtreleri güncelle ve yeniden yükle
  Future<void> updateFilters(FairFilters filters) async {
    await loadFairs(filters: filters);
  }

  /// Yenile
  Future<void> refresh() async {
    await loadFairs(filters: state.filters);
  }
}

final fairListProvider = NotifierProvider<FairListNotifier, FairListState>(() {
  return FairListNotifier();
});

/// Tek fuar detayı provider
final fairDetailProvider =
    FutureProvider.family<Fair?, int>((ref, fairId) async {
  final repository = ref.watch(fairRepositoryProvider);
  return repository.getFairById(fairId);
});

/// Slug ile fuar provider
final fairBySlugProvider =
    FutureProvider.family<Fair?, String>((ref, slug) async {
  final repository = ref.watch(fairRepositoryProvider);
  return repository.getFairBySlug(slug);
});

/// Kategoriye göre fuarlar provider
final fairsByCategoryProvider =
    FutureProvider.family<List<Fair>, String>((ref, category) async {
  final repository = ref.watch(fairRepositoryProvider);
  return repository.getFairsByCategory(category);
});

/// Ülkeye göre fuarlar provider
final fairsByCountryProvider =
    FutureProvider.family<List<Fair>, String>((ref, countryCode) async {
  final repository = ref.watch(fairRepositoryProvider);
  return repository.getFairsByCountry(countryCode);
});
