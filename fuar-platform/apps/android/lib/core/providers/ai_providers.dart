import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../repositories/repositories.dart';
import 'core_providers.dart';
import 'auth_providers.dart';

/// AI arama state
class AiSearchState {
  final String query;
  final AiSearchResult? result;
  final List<Fair> fairs;
  final bool isLoading;
  final String? error;
  
  const AiSearchState({
    this.query = '',
    this.result,
    this.fairs = const [],
    this.isLoading = false,
    this.error,
  });
  
  AiSearchState copyWith({
    String? query,
    AiSearchResult? result,
    List<Fair>? fairs,
    bool? isLoading,
    String? error,
  }) {
    return AiSearchState(
      query: query ?? this.query,
      result: result ?? this.result,
      fairs: fairs ?? this.fairs,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// AI arama notifier
class AiSearchNotifier extends Notifier<AiSearchState> {
  @override
  AiSearchState build() {
    return const AiSearchState();
  }
  
  GeminiService get _geminiService => ref.read(geminiServiceProvider);
  FairRepository get _fairRepository => ref.read(fairRepositoryProvider);
  
  /// Doğal dil ile ara
  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      state = const AiSearchState();
      return;
    }
    
    state = state.copyWith(
      query: query,
      isLoading: true,
      error: null,
    );
    
    try {
      // AI'dan sonuçları al
      final result = await _geminiService.searchWithNaturalLanguage(query);
      
      // Fuar detaylarını getir
      final fairs = await _fairRepository.getFairsByIds(result.fairIds);
      
      state = state.copyWith(
        result: result,
        fairs: fairs,
        isLoading: false,
      );
    } on GeminiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.isRateLimited 
            ? 'Çok fazla istek gönderildi. Lütfen bekleyin.'
            : e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }
  
  void clear() {
    state = const AiSearchState();
  }
}

final aiSearchProvider = NotifierProvider<AiSearchNotifier, AiSearchState>(() {
  return AiSearchNotifier();
});

/// AI önerileri provider
final aiRecommendationsProvider = FutureProvider<List<Fair>>((ref) async {
  final isAuthenticated = ref.watch(isAuthenticatedProvider);
  if (!isAuthenticated) return [];
  
  final geminiService = ref.watch(geminiServiceProvider);
  final fairRepository = ref.watch(fairRepositoryProvider);
  final profileRepository = ref.watch(profileRepositoryProvider);
  
  try {
    // Kullanıcı tercihlerini al
    final profile = await profileRepository.getCurrentProfile();
    if (profile == null || profile.preferredCategories.isEmpty) {
      return [];
    }
    
    // AI önerilerini al
    final recommendations = await geminiService.getRecommendations(
      preferredCategories: profile.preferredCategories,
      preferredCountries: profile.preferredCountries,
    );
    
    // Fuar detaylarını getir
    return fairRepository.getFairsByIds(recommendations.fairIds);
  } on GeminiException {
    return [];
  }
});

/// Fuar özeti provider
final fairSummaryProvider = FutureProvider.family<AiSummary?, Fair>((ref, fair) async {
  // Eğer zaten AI özeti varsa, parse et
  if (fair.aiSummary != null) {
    return AiSummary(
      summary: fair.aiSummary!,
      highlights: [],
      targetAudience: [],
    );
  }
  
  final geminiService = ref.watch(geminiServiceProvider);
  
  try {
    return await geminiService.getFairSummary(
      fairId: fair.id,
      fairName: fair.name,
      description: fair.description,
      categories: fair.categories,
    );
  } on GeminiException {
    return null;
  }
});

/// AI chat state
class AiChatMessage {
  final String content;
  final bool isUser;
  final DateTime timestamp;
  final List<int>? relatedFairIds;
  
  const AiChatMessage({
    required this.content,
    required this.isUser,
    required this.timestamp,
    this.relatedFairIds,
  });
}

class AiChatState {
  final List<AiChatMessage> messages;
  final bool isLoading;
  final String? error;
  
  const AiChatState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
  });
  
  AiChatState copyWith({
    List<AiChatMessage>? messages,
    bool? isLoading,
    String? error,
  }) {
    return AiChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// AI chat notifier
class AiChatNotifier extends Notifier<AiChatState> {
  @override
  AiChatState build() {
    return const AiChatState();
  }
  
  GeminiService get _geminiService => ref.read(geminiServiceProvider);
  
  Future<void> sendMessage(String message) async {
    if (message.trim().isEmpty) return;
    
    // Kullanıcı mesajını ekle
    final userMessage = AiChatMessage(
      content: message,
      isUser: true,
      timestamp: DateTime.now(),
    );
    
    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isLoading: true,
      error: null,
    );
    
    try {
      // Geçmiş mesajları hazırla
      final history = state.messages
          .take(10) // Son 10 mesaj
          .map((m) => {
            'role': m.isUser ? 'user' : 'assistant',
            'content': m.content,
          })
          .toList();
      
      // AI yanıtını al
      final response = await _geminiService.chat(
        message: message,
        history: history,
      );
      
      // AI mesajını ekle
      final aiMessage = AiChatMessage(
        content: response.message,
        isUser: false,
        timestamp: DateTime.now(),
        relatedFairIds: response.relatedFairIds,
      );
      
      state = state.copyWith(
        messages: [...state.messages, aiMessage],
        isLoading: false,
      );
    } on GeminiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
    }
  }
  
  void clearChat() {
    state = const AiChatState();
  }
}

final aiChatProvider = NotifierProvider<AiChatNotifier, AiChatState>(() {
  return AiChatNotifier();
});
