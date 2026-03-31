import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../repositories/repositories.dart';
import '../services/services.dart';

/// Supabase client provider
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

/// Repository Providers
final fairRepositoryProvider = Provider<FairRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return FairRepository(client);
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return ProfileRepository(client);
});

final favoriteRepositoryProvider = Provider<FavoriteRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return FavoriteRepository(client);
});

final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return ReminderRepository(client);
});

final referenceRepositoryProvider = Provider<ReferenceRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return ReferenceRepository(client);
});

/// Service Providers
final authServiceProvider = Provider<AuthService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return AuthService(client);
});

final geminiServiceProvider = Provider<GeminiService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return GeminiService(client);
});
