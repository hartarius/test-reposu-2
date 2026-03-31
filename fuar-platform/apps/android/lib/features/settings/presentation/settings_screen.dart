import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/theme/glassmorphism.dart';
import '../../../core/providers/providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final themeMode = _parseThemeMode(settings.themeMode);
    final notificationsEnabled = settings.notificationsEnabled;
    final language = settings.language;

    return GlassScaffold(
      appBar: GlassAppBar(
        title: 'Ayarlar',
        leading: GlassButton(
          onPressed: () => context.pop(),
          padding: const EdgeInsets.all(8),
          child: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Görünüm Ayarları
          _SettingsSection(
            title: 'Görünüm',
            icon: Icons.palette_outlined,
            children: [
              _SettingsTile(
                icon: Icons.dark_mode_outlined,
                title: 'Tema',
                subtitle: _getThemeName(themeMode),
                onTap: () => _showThemeDialog(context, ref),
              ),
              _SettingsTile(
                icon: Icons.language_outlined,
                title: 'Dil',
                subtitle: language == 'tr' ? 'Türkçe' : 'English',
                onTap: () => _showLanguageDialog(context, ref),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Bildirim Ayarları
          _SettingsSection(
            title: 'Bildirimler',
            icon: Icons.notifications_outlined,
            children: [
              _SettingsSwitch(
                icon: Icons.notifications_active_outlined,
                title: 'Push Bildirimleri',
                subtitle: 'Yaklaşan fuarlar için hatırlatmalar al',
                value: notificationsEnabled,
                onChanged: (value) {
                  ref
                      .read(settingsProvider.notifier)
                      .setNotificationsEnabled(value);
                },
              ),
              _SettingsTile(
                icon: Icons.access_time,
                title: 'Hatırlatma Zamanı',
                subtitle: 'Fuar başlamadan 1 gün önce',
                onTap: () => _showReminderDialog(context),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Hesap Ayarları
          _SettingsSection(
            title: 'Hesap',
            icon: Icons.person_outline,
            children: [
              _SettingsTile(
                icon: Icons.manage_accounts_outlined,
                title: 'Hesap Bilgileri',
                subtitle: 'Profil ve giriş ayarları',
                onTap: () => context.push('/account'),
              ),
              _SettingsTile(
                icon: Icons.favorite_outline,
                title: 'Tercihler',
                subtitle: 'Kategoriler ve ülkeler',
                onTap: () => context.push('/profile'),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Veri ve Gizlilik
          _SettingsSection(
            title: 'Veri ve Gizlilik',
            icon: Icons.security_outlined,
            children: [
              _SettingsTile(
                icon: Icons.download_outlined,
                title: 'Verilerimi İndir',
                subtitle: 'Tüm verilerini dışa aktar',
                onTap: () => _showExportDialog(context),
              ),
              _SettingsTile(
                icon: Icons.delete_outline,
                title: 'Önbelleği Temizle',
                subtitle: 'Geçici dosyaları sil',
                onTap: () => _showClearCacheDialog(context),
              ),
              _SettingsTile(
                icon: Icons.privacy_tip_outlined,
                title: 'Gizlilik Politikası',
                onTap: () {},
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Hakkında
          _SettingsSection(
            title: 'Hakkında',
            icon: Icons.info_outline,
            children: [
              _SettingsTile(
                icon: Icons.star_outline,
                title: 'Uygulamayı Değerlendir',
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.feedback_outlined,
                title: 'Geri Bildirim Gönder',
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.code,
                title: 'Versiyon',
                subtitle: '1.0.0 (Build 1)',
                onTap: null,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Çıkış Butonu
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: GlassButton(
              onPressed: () => _showLogoutDialog(context),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    'Çıkış Yap',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  ThemeMode _parseThemeMode(String mode) {
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String _getThemeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Açık';
      case ThemeMode.dark:
        return 'Koyu';
      case ThemeMode.system:
        return 'Sistem';
    }
  }

  void _showThemeDialog(BuildContext context, WidgetRef ref) {
    final settings = ref.read(settingsProvider);
    showDialog(
      context: context,
      builder: (context) => _GlassDialog(
        title: 'Tema Seçin',
        children: [
          _DialogOption(
            icon: Icons.light_mode,
            label: 'Açık',
            selected: settings.themeMode == 'light',
            onTap: () {
              ref.read(settingsProvider.notifier).setThemeMode('light');
              Navigator.pop(context);
            },
          ),
          _DialogOption(
            icon: Icons.dark_mode,
            label: 'Koyu',
            selected: settings.themeMode == 'dark',
            onTap: () {
              ref.read(settingsProvider.notifier).setThemeMode('dark');
              Navigator.pop(context);
            },
          ),
          _DialogOption(
            icon: Icons.settings_suggest,
            label: 'Sistem',
            selected: settings.themeMode == 'system',
            onTap: () {
              ref.read(settingsProvider.notifier).setThemeMode('system');
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, WidgetRef ref) {
    final settings = ref.read(settingsProvider);
    showDialog(
      context: context,
      builder: (context) => _GlassDialog(
        title: 'Dil Seçin',
        children: [
          _DialogOption(
            icon: Icons.flag,
            label: 'Türkçe',
            selected: settings.language == 'tr',
            onTap: () {
              ref.read(settingsProvider.notifier).setLanguage('tr');
              Navigator.pop(context);
            },
          ),
          _DialogOption(
            icon: Icons.flag_outlined,
            label: 'English',
            selected: settings.language == 'en',
            onTap: () {
              ref.read(settingsProvider.notifier).setLanguage('en');
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  void _showReminderDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _GlassDialog(
        title: 'Hatırlatma Zamanı',
        children: [
          _DialogOption(
            icon: Icons.alarm,
            label: '1 gün önce',
            selected: true,
            onTap: () => Navigator.pop(context),
          ),
          _DialogOption(
            icon: Icons.alarm,
            label: '3 gün önce',
            selected: false,
            onTap: () => Navigator.pop(context),
          ),
          _DialogOption(
            icon: Icons.alarm,
            label: '1 hafta önce',
            selected: false,
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _showExportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _GlassDialog(
        title: 'Verileri İndir',
        message: 'Tüm verileriniz bir dosya olarak indirilecek.',
        actions: [
          GlassButton(
            onPressed: () => Navigator.pop(context),
            isOutlined: true,
            child: const Text('İptal', style: TextStyle(color: Colors.white70)),
          ),
          GlassButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Veriler indiriliyor...')),
              );
            },
            child: const Text('İndir', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showClearCacheDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _GlassDialog(
        title: 'Önbelleği Temizle',
        message: 'Geçici dosyalar silinecek. Bu işlem geri alınamaz.',
        actions: [
          GlassButton(
            onPressed: () => Navigator.pop(context),
            isOutlined: true,
            child: const Text('İptal', style: TextStyle(color: Colors.white70)),
          ),
          GlassButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Önbellek temizlendi')),
              );
            },
            child: const Text('Temizle', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _GlassDialog(
        title: 'Çıkış Yap',
        message: 'Hesabınızdan çıkış yapmak istediğinize emin misiniz?',
        actions: [
          GlassButton(
            onPressed: () => Navigator.pop(context),
            isOutlined: true,
            child: const Text('İptal', style: TextStyle(color: Colors.white70)),
          ),
          GlassButton(
            onPressed: () async {
              Navigator.pop(context);
              await Supabase.instance.client.auth.signOut();
              if (context.mounted) {
                context.go('/login');
              }
            },
            child:
                const Text('Çıkış Yap', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// HELPER WIDGETS
// ═══════════════════════════════════════════════════════════════════

class _SettingsSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SettingsSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Row(
            children: [
              Icon(icon, size: 18, color: GlassTheme.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: GlassTheme.primary,
                ),
              ),
            ],
          ),
        ),
        GlassCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(GlassTheme.cardBorderRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: GlassTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: GlassTheme.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.chevron_right,
                size: 20,
                color: Colors.white.withOpacity(0.4),
              ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSwitch extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitch({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: GlassTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: GlassTheme.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.6),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: GlassTheme.primary,
          ),
        ],
      ),
    );
  }
}

class _GlassDialog extends StatelessWidget {
  final String title;
  final String? message;
  final List<Widget>? children;
  final List<Widget>? actions;

  const _GlassDialog({
    required this.title,
    this.message,
    this.children,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 12),
              Text(
                message!,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (children != null) ...[
              const SizedBox(height: 16),
              ...children!,
            ],
            if (actions != null) ...[
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: actions!
                    .map((a) => Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: a,
                        ))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DialogOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DialogOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? GlassTheme.primary.withOpacity(0.2) : null,
          borderRadius: BorderRadius.circular(12),
          border: selected
              ? Border.all(color: GlassTheme.primary.withOpacity(0.5))
              : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: GlassTheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  color: Colors.white,
                ),
              ),
            ),
            if (selected)
              Icon(Icons.check_circle, size: 20, color: GlassTheme.primary),
          ],
        ),
      ),
    );
  }
}
