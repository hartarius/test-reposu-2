import 'package:freezed_annotation/freezed_annotation.dart';

part 'ai_response.freezed.dart';
part 'ai_response.g.dart';

/// Gemini AI yanıt modelleri

/// AI öneri yanıtı
@freezed
class AiRecommendation with _$AiRecommendation {
  const factory AiRecommendation({
    required List<int> fairIds,
    required String reasoning,
    @Default([]) List<String> suggestedCategories,
  }) = _AiRecommendation;

  factory AiRecommendation.fromJson(Map<String, dynamic> json) =>
      _$AiRecommendationFromJson(json);
}

/// AI arama yanıtı
@freezed
class AiSearchResult with _$AiSearchResult {
  const factory AiSearchResult({
    required List<int> fairIds,
    required String interpretation,
    AiSearchFilters? extractedFilters,
  }) = _AiSearchResult;

  factory AiSearchResult.fromJson(Map<String, dynamic> json) =>
      _$AiSearchResultFromJson(json);
}

/// AI'ın aramadan çıkardığı filtreler
@freezed
class AiSearchFilters with _$AiSearchFilters {
  const factory AiSearchFilters({
    @Default([]) List<String> categories,
    @Default([]) List<String> countries,
    @Default([]) List<String> cities,
    String? dateRange,
  }) = _AiSearchFilters;

  factory AiSearchFilters.fromJson(Map<String, dynamic> json) =>
      _$AiSearchFiltersFromJson(json);
}

/// AI fuar özeti
@freezed
class AiSummary with _$AiSummary {
  const factory AiSummary({
    required String summary,
    @Default([]) List<String> highlights,
    @Default([]) List<String> targetAudience,
    String? recommendation,
  }) = _AiSummary;

  factory AiSummary.fromJson(Map<String, dynamic> json) =>
      _$AiSummaryFromJson(json);
}

/// AI chat yanıtı
@freezed
class AiChatResponse with _$AiChatResponse {
  const factory AiChatResponse({
    required String message,
    @Default([]) List<int> relatedFairIds,
    @Default([]) List<String> suggestedActions,
  }) = _AiChatResponse;

  factory AiChatResponse.fromJson(Map<String, dynamic> json) =>
      _$AiChatResponseFromJson(json);
}

/// Gemini proxy isteği
@freezed
class GeminiRequest with _$GeminiRequest {
  const factory GeminiRequest({
    required String action, // recommend, search, summarize, chat
    required Map<String, dynamic> payload,
  }) = _GeminiRequest;

  factory GeminiRequest.fromJson(Map<String, dynamic> json) =>
      _$GeminiRequestFromJson(json);
}
