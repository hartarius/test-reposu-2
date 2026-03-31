import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile.freezed.dart';
part 'profile.g.dart';

/// Kullanıcı profili - Supabase profiles tablosuyla mapping
@freezed
class Profile with _$Profile {
  const factory Profile({
    required String id, // UUID
    String? displayName,
    String? avatarUrl,
    
    // Tercihler
    @Default([]) List<String> preferredCategories,
    @Default([]) List<String> preferredCountries,
    @Default([]) List<String> preferredCities,
    
    // Bildirim ayarları
    NotificationSettings? notificationSettings,
    
    // Meta
    @Default('tr') String language,
    @Default('Europe/Istanbul') String timezone,
    
    // Timestamps
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Profile;

  factory Profile.fromJson(Map<String, dynamic> json) => _$ProfileFromJson(json);
}

/// Bildirim ayarları
@freezed
class NotificationSettings with _$NotificationSettings {
  const factory NotificationSettings({
    @Default(true) bool emailNewFairs,
    @Default(true) bool emailReminders,
    @Default(true) bool pushEnabled,
    @Default(7) int reminderDaysBefore,
  }) = _NotificationSettings;

  factory NotificationSettings.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingsFromJson(json);
}
