import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _keyTheme = 'theme_mode';
const _keyNotifications = 'notifications_enabled';
const _keyLanguage = 'language';

class SettingsState {
  final String themeMode;
  final bool notificationsEnabled;
  final String language;

  const SettingsState({
    this.themeMode = 'system',
    this.notificationsEnabled = true,
    this.language = 'tr',
  });

  SettingsState copyWith({
    String? themeMode,
    bool? notificationsEnabled,
    String? language,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      language: language ?? this.language,
    );
  }

  Map<String, dynamic> toJson() => {
        _keyTheme: themeMode,
        _keyNotifications: notificationsEnabled,
        _keyLanguage: language,
      };

  factory SettingsState.fromJson(Map<String, dynamic> json) {
    return SettingsState(
      themeMode: json[_keyTheme] as String? ?? 'system',
      notificationsEnabled: json[_keyNotifications] as bool? ?? true,
      language: json[_keyLanguage] as String? ?? 'tr',
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(const SettingsState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeMode = prefs.getString(_keyTheme) ?? 'system';
      final notificationsEnabled = prefs.getBool(_keyNotifications) ?? true;
      final language = prefs.getString(_keyLanguage) ?? 'tr';

      state = SettingsState(
        themeMode: themeMode,
        notificationsEnabled: notificationsEnabled,
        language: language,
      );
    } catch (e) {
      // Use defaults
    }
  }

  Future<void> setThemeMode(String mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyTheme, mode);
  }

  Future<void> setNotificationsEnabled(bool value) async {
    state = state.copyWith(notificationsEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyNotifications, value);
  }

  Future<void> setLanguage(String lang) async {
    state = state.copyWith(language: lang);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, lang);
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});
