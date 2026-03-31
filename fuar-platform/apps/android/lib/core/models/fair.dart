import 'package:freezed_annotation/freezed_annotation.dart';

part 'fair.freezed.dart';
part 'fair.g.dart';

/// Fuar modeli - Supabase fairs tablosuyla 1:1 mapping
@freezed
class Fair with _$Fair {
  const factory Fair({
    required int id,
    required String name,
    required String slug,
    String? description,

    // Tarihler
    required DateTime startDate,
    required DateTime endDate,

    // Lokasyon
    required String countryCode,
    required String city,
    String? venue,
    String? address,
    double? latitude,
    double? longitude,

    // Kategoriler
    @Default([]) List<String> categories,

    // AI Generated
    String? aiSummary,
    @Default([]) List<String> aiKeywords,

    // Meta
    String? websiteUrl,
    String? logoUrl,

    // Source
    required String source,
    required String sourceId,
    String? sourceUrl,

    // Status
    @Default('active') String status,
    @Default(false) bool isVerified,

    // Timestamps
    DateTime? createdAt,
    DateTime? updatedAt,

    // UI state (client-side only)
    @Default(false) bool isFavorite,
  }) = _Fair;

  factory Fair.fromJson(Map<String, dynamic> json) => _$FairFromJson(json);
}

/// Fuar listesi için pagination response
@freezed
class FairListResponse with _$FairListResponse {
  const factory FairListResponse({
    required List<Fair> fairs,
    required int total,
    required int page,
    required int pageSize,
    required bool hasMore,
  }) = _FairListResponse;

  factory FairListResponse.fromJson(Map<String, dynamic> json) =>
      _$FairListResponseFromJson(json);
}

/// Fuar filtreleri
@freezed
class FairFilters with _$FairFilters {
  const factory FairFilters({
    String? query,
    @Default([]) List<String> categories,
    @Default([]) List<String> countries,
    @Default([]) List<String> cities,
    DateTime? startDateFrom,
    DateTime? startDateTo,
    @Default(['active']) List<String> statuses,
    @Default('start_date') String sortBy,
    @Default(true) bool ascending,
  }) = _FairFilters;

  factory FairFilters.fromJson(Map<String, dynamic> json) =>
      _$FairFiltersFromJson(json);
}
