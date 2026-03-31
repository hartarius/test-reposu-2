import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

/// Kullanıcı profili veritabanı işlemleri
class ProfileRepository {
  final SupabaseClient _client;
  
  ProfileRepository(this._client);
  
  /// Mevcut kullanıcının profilini getir
  Future<Profile?> getCurrentProfile() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;
    
    return getProfileById(userId);
  }
  
  /// ID ile profil getir
  Future<Profile?> getProfileById(String id) async {
    final response = await _client
        .from('profiles')
        .select()
        .eq('id', id)
        .maybeSingle();
    
    if (response == null) return null;
    return Profile.fromJson(_mapProfileJson(response));
  }
  
  /// Profil güncelle
  Future<Profile> updateProfile(Profile profile) async {
    final response = await _client
        .from('profiles')
        .update(_profileToJson(profile))
        .eq('id', profile.id)
        .select()
        .single();
    
    return Profile.fromJson(_mapProfileJson(response));
  }
  
  /// Tercih edilen kategorileri güncelle
  Future<void> updatePreferredCategories(List<String> categories) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');
    
    await _client
        .from('profiles')
        .update({'preferred_categories': categories})
        .eq('id', userId);
  }
  
  /// Tercih edilen ülkeleri güncelle
  Future<void> updatePreferredCountries(List<String> countries) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');
    
    await _client
        .from('profiles')
        .update({'preferred_countries': countries})
        .eq('id', userId);
  }
  
  /// FCM token güncelle (push notifications)
  Future<void> updateFcmToken(String token) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;
    
    await _client
        .from('profiles')
        .update({'fcm_token': token})
        .eq('id', userId);
  }
  
  /// Bildirim ayarlarını güncelle
  Future<void> updateNotificationSettings(NotificationSettings settings) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');
    
    await _client
        .from('profiles')
        .update({
          'notification_settings': {
            'email_new_fairs': settings.emailNewFairs,
            'email_reminders': settings.emailReminders,
            'push_enabled': settings.pushEnabled,
            'reminder_days_before': settings.reminderDaysBefore,
          }
        })
        .eq('id', userId);
  }
  
  // Helper: Map database columns to Dart fields
  Map<String, dynamic> _mapProfileJson(Map<String, dynamic> json) {
    return {
      'id': json['id'],
      'displayName': json['display_name'],
      'avatarUrl': json['avatar_url'],
      'preferredCategories': json['preferred_categories'] ?? [],
      'preferredCountries': json['preferred_countries'] ?? [],
      'preferredCities': json['preferred_cities'] ?? [],
      'notificationSettings': json['notification_settings'] != null
          ? {
              'emailNewFairs': json['notification_settings']['email_new_fairs'] ?? true,
              'emailReminders': json['notification_settings']['email_reminders'] ?? true,
              'pushEnabled': json['notification_settings']['push_enabled'] ?? true,
              'reminderDaysBefore': json['notification_settings']['reminder_days_before'] ?? 7,
            }
          : null,
      'language': json['language'],
      'timezone': json['timezone'],
      'createdAt': json['created_at'],
      'updatedAt': json['updated_at'],
    };
  }
  
  // Helper: Convert Profile to database JSON
  Map<String, dynamic> _profileToJson(Profile profile) {
    return {
      'display_name': profile.displayName,
      'avatar_url': profile.avatarUrl,
      'preferred_categories': profile.preferredCategories,
      'preferred_countries': profile.preferredCountries,
      'preferred_cities': profile.preferredCities,
      'language': profile.language,
      'timezone': profile.timezone,
    };
  }
}
