import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/models/models.dart';
import '../../../core/providers/providers.dart';
import '../../../shared/theme/glassmorphism.dart';

/// Kullanıcı profili provider
final userProfileProvider = FutureProvider<Profile?>((ref) async {
  final isAuthenticated = ref.watch(isAuthenticatedProvider);
  if (!isAuthenticated) return null;

  final repository = ref.watch(profileRepositoryProvider);
  return repository.getCurrentProfile();
});

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuthenticated = ref.watch(isAuthenticatedProvider);
    final user = ref.watch(currentUserProvider);
    final profileAsync = ref.watch(userProfileProvider);

    if (!isAuthenticated) {
      return const _NotLoggedInView();
    }

    return GlassScaffold(
      appBar: GlassAppBar(
        title: 'Profilim',
        actions: [
          GlassButton(
            onPressed: () => context.push('/settings'),
            padding: const EdgeInsets.all(8),
            child: const Icon(Icons.settings_outlined, color: Colors.white),
          ),
        ],
      ),
      body: profileAsync.when(
        data: (profile) => _ProfileContent(user: user, profile: profile),
        loading: () => Center(
          child: GlassContainer(
            padding: const EdgeInsets.all(24),
            borderRadius: 20,
            child: const CircularProgressIndicator(color: Colors.white),
          ),
        ),
        error: (e, _) => Center(
          child: GlassCard(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.error_outline,
                      size: 48, color: Colors.redAccent),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Profil yüklenemedi',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                const SizedBox(height: 16),
                GlassButton(
                  onPressed: () => ref.invalidate(userProfileProvider),
                  child: const Text('Tekrar Dene',
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileContent extends ConsumerWidget {
  final User? user;
  final Profile? profile;

  const _ProfileContent({this.user, this.profile});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    final countries = ref.watch(countriesProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Profile header
        _ProfileHeader(user: user, profile: profile),

        const SizedBox(height: 24),

        // AI Recommendations
        if (profile != null && profile!.preferredCategories.isNotEmpty) ...[
          _AiRecommendationsCard(),
          const SizedBox(height: 24),
        ],

        // Preferences section
        _SectionTitle(title: 'Tercihlerim', icon: Icons.tune),
        const SizedBox(height: 8),
        _GlassPreferenceCard(
          title: 'İlgi Alanlarım',
          subtitle: profile?.preferredCategories.isNotEmpty == true
              ? profile!.preferredCategories.take(3).join(', ')
              : 'Henüz seçilmedi',
          icon: Icons.category_outlined,
          onTap: () {
            _showCategoryPicker(context, ref, categories, profile);
          },
        ),
        const SizedBox(height: 8),
        _GlassPreferenceCard(
          title: 'Takip Ettiğim Ülkeler',
          subtitle: profile?.preferredCountries.isNotEmpty == true
              ? profile!.preferredCountries.take(3).join(', ')
              : 'Henüz seçilmedi',
          icon: Icons.public,
          onTap: () {
            _showCountryPicker(context, ref, countries, profile);
          },
        ),

        const SizedBox(height: 24),

        // Notifications section
        _SectionTitle(title: 'Bildirimler', icon: Icons.notifications_outlined),
        const SizedBox(height: 8),
        _GlassToggleCard(
          title: 'Push Bildirimleri',
          subtitle: 'Yeni fuarlar ve hatırlatıcılar',
          icon: Icons.notifications_active_outlined,
          value: profile?.notificationSettings?.pushEnabled ?? true,
          onChanged: (value) async {
            if (profile == null) return;
            final newSettings = NotificationSettings(
              emailNewFairs:
                  profile!.notificationSettings?.emailNewFairs ?? true,
              emailReminders:
                  profile!.notificationSettings?.emailReminders ?? true,
              pushEnabled: value,
              reminderDaysBefore:
                  profile!.notificationSettings?.reminderDaysBefore ?? 7,
            );
            await ref
                .read(profileRepositoryProvider)
                .updateNotificationSettings(newSettings);
            ref.invalidate(userProfileProvider);
          },
        ),
        const SizedBox(height: 8),
        _GlassToggleCard(
          title: 'E-posta Bildirimleri',
          subtitle: 'Haftalık özet ve öneriler',
          icon: Icons.email_outlined,
          value: profile?.notificationSettings?.emailNewFairs ?? true,
          onChanged: (value) async {
            if (profile == null) return;
            final newSettings = NotificationSettings(
              emailNewFairs: value,
              emailReminders: value,
              pushEnabled: profile!.notificationSettings?.pushEnabled ?? true,
              reminderDaysBefore:
                  profile!.notificationSettings?.reminderDaysBefore ?? 7,
            );
            await ref
                .read(profileRepositoryProvider)
                .updateNotificationSettings(newSettings);
            ref.invalidate(userProfileProvider);
          },
        ),

        const SizedBox(height: 24),

        // Actions section
        _SectionTitle(title: 'Hesap', icon: Icons.manage_accounts_outlined),
        const SizedBox(height: 8),
        _GlassActionCard(
          title: 'Hesap Bilgileri',
          icon: Icons.person_outline,
          onTap: () => context.push('/account'),
        ),
        const SizedBox(height: 8),
        _GlassActionCard(
          title: 'Gizlilik Politikası',
          icon: Icons.privacy_tip_outlined,
          onTap: () {
            // TODO: Show privacy policy
          },
        ),
        const SizedBox(height: 8),
        _GlassActionCard(
          title: 'Yardım & Destek',
          icon: Icons.help_outline,
          onTap: () {
            // TODO: Show help
          },
        ),

        const SizedBox(height: 24),

        // Logout button
        GlassContainer(
          borderRadius: 16,
          borderColor: Colors.redAccent.withOpacity(0.5),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: AlertDialog(
                      backgroundColor: Colors.grey[900]?.withOpacity(0.9),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                      title: const Text('Çıkış Yap',
                          style: TextStyle(color: Colors.white)),
                      content: const Text(
                        'Hesabınızdan çıkmak istediğinizden emin misiniz?',
                        style: TextStyle(color: Colors.white70),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('İptal'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                          ),
                          child: const Text('Çıkış Yap',
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                );

                if (confirm == true) {
                  await ref.read(authNotifierProvider.notifier).signOut();
                  if (context.mounted) {
                    context.go('/explore');
                  }
                }
              },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout, color: Colors.redAccent.shade100),
                    const SizedBox(width: 12),
                    Text(
                      'Çıkış Yap',
                      style: TextStyle(
                        color: Colors.redAccent.shade100,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 32),

        // App version
        Center(
          child: GlassChip(
            label: 'Versiyon 1.0.0',
            icon: Icons.info_outline,
          ),
        ),

        const SizedBox(height: 16),
      ],
    );
  }

  void _showCategoryPicker(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<Category>> categoriesAsync,
    Profile? profile,
  ) {
    final selected = Set<String>.from(profile?.preferredCategories ?? []);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) => StatefulBuilder(
            builder: (context, setState) => Container(
              decoration: BoxDecoration(
                color: Colors.grey[900]?.withOpacity(0.85),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Column(
                children: [
                  // Handle bar
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white30,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.category_outlined,
                                color: Colors.white70),
                            const SizedBox(width: 12),
                            const Text(
                              'İlgi Alanlarını Seç',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        GlassButton(
                          onPressed: () async {
                            Navigator.pop(context);
                            await ref
                                .read(profileRepositoryProvider)
                                .updatePreferredCategories(selected.toList());
                            ref.invalidate(userProfileProvider);
                            ref.invalidate(aiRecommendationsProvider);
                          },
                          child: const Text('Kaydet',
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                  Divider(color: Colors.white.withOpacity(0.1)),
                  Expanded(
                    child: categoriesAsync.when(
                      data: (categories) => ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final cat = categories[index];
                          final isSelected = selected.contains(cat.slug);
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: GlassContainer(
                              borderRadius: 12,
                              backgroundColor: isSelected
                                  ? Colors.blue.withOpacity(0.2)
                                  : null,
                              child: CheckboxListTile(
                                title: Text(
                                  cat.nameTr ?? cat.nameEn,
                                  style: const TextStyle(color: Colors.white),
                                ),
                                checkColor: Colors.white,
                                activeColor: Colors.blue,
                                value: isSelected,
                                onChanged: (value) {
                                  setState(() {
                                    if (value == true) {
                                      selected.add(cat.slug);
                                    } else {
                                      selected.remove(cat.slug);
                                    }
                                  });
                                },
                              ),
                            ),
                          );
                        },
                      ),
                      loading: () => const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                      error: (e, _) => Center(
                        child: Text('Hata: $e',
                            style: const TextStyle(color: Colors.redAccent)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showCountryPicker(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<Country>> countriesAsync,
    Profile? profile,
  ) {
    final selected = Set<String>.from(profile?.preferredCountries ?? []);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) => StatefulBuilder(
            builder: (context, setState) => Container(
              decoration: BoxDecoration(
                color: Colors.grey[900]?.withOpacity(0.85),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Column(
                children: [
                  // Handle bar
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white30,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.public, color: Colors.white70),
                            const SizedBox(width: 12),
                            const Text(
                              'Ülkeleri Seç',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        GlassButton(
                          onPressed: () async {
                            Navigator.pop(context);
                            await ref
                                .read(profileRepositoryProvider)
                                .updatePreferredCountries(selected.toList());
                            ref.invalidate(userProfileProvider);
                            ref.invalidate(aiRecommendationsProvider);
                          },
                          child: const Text('Kaydet',
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                  Divider(color: Colors.white.withOpacity(0.1)),
                  Expanded(
                    child: countriesAsync.when(
                      data: (countries) => ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        itemCount: countries.length,
                        itemBuilder: (context, index) {
                          final country = countries[index];
                          final isSelected = selected.contains(country.code);
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: GlassContainer(
                              borderRadius: 12,
                              backgroundColor: isSelected
                                  ? Colors.green.withOpacity(0.2)
                                  : null,
                              child: CheckboxListTile(
                                title: Text(
                                  country.nameTr ?? country.nameEn,
                                  style: const TextStyle(color: Colors.white),
                                ),
                                subtitle: Text(
                                  country.code,
                                  style: const TextStyle(color: Colors.white54),
                                ),
                                checkColor: Colors.white,
                                activeColor: Colors.green,
                                value: isSelected,
                                onChanged: (value) {
                                  setState(() {
                                    if (value == true) {
                                      selected.add(country.code);
                                    } else {
                                      selected.remove(country.code);
                                    }
                                  });
                                },
                              ),
                            ),
                          );
                        },
                      ),
                      loading: () => const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                      error: (e, _) => Center(
                        child: Text('Hata: $e',
                            style: const TextStyle(color: Colors.redAccent)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AiRecommendationsCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recommendationsAsync = ref.watch(aiRecommendationsProvider);

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.purple.shade400, Colors.blue.shade400],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.auto_awesome,
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Önerileri',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Gemini 2.0 Flash ile güçlendirildi',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'BETA',
                  style: TextStyle(
                    color: Colors.purpleAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          recommendationsAsync.when(
            data: (fairs) {
              if (fairs.isEmpty) {
                return Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.white54, size: 18),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'İlgi alanlarınıza göre öneri bulunamadı',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle,
                                color: Colors.greenAccent, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              '${fairs.length} öneri hazır',
                              style: const TextStyle(
                                color: Colors.greenAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GlassButton(
                    onPressed: () => context.push('/recommendations'),
                    width: double.infinity,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.arrow_forward,
                            color: Colors.white, size: 18),
                        const SizedBox(width: 8),
                        const Text(
                          'Önerileri Gör',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
            loading: () => Row(
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.purpleAccent.shade100,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'AI öneriler hazırlanıyor...',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
            error: (e, _) => Row(
              children: [
                const Icon(Icons.error_outline,
                    color: Colors.redAccent, size: 18),
                const SizedBox(width: 8),
                const Text(
                  'Öneriler yüklenemedi',
                  style: TextStyle(color: Colors.redAccent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotLoggedInView extends StatelessWidget {
  const _NotLoggedInView();

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: const GlassAppBar(title: 'Profilim'),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: GlassCard(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Animated icon container
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.blue.withOpacity(0.3),
                        Colors.purple.withOpacity(0.3),
                      ],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: const Icon(
                    Icons.person_outline,
                    size: 64,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Profilinizi oluşturun',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Giriş yaparak kişiselleştirilmiş fuar önerileri alabilir, favori fuarlarınızı kaydedebilirsiniz.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Features list
                _FeatureItem(
                  icon: Icons.auto_awesome,
                  text: 'AI destekli kişisel öneriler',
                  color: Colors.purpleAccent,
                ),
                const SizedBox(height: 12),
                _FeatureItem(
                  icon: Icons.favorite,
                  text: 'Favori fuarları kaydet',
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 12),
                _FeatureItem(
                  icon: Icons.notifications_active,
                  text: 'Hatırlatıcılar al',
                  color: Colors.orangeAccent,
                ),

                const SizedBox(height: 32),

                // Login button
                GlassButton(
                  onPressed: () => context.push('/login'),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.login, color: Colors.white),
                      const SizedBox(width: 12),
                      const Text(
                        'Giriş Yap',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Register link
                TextButton(
                  onPressed: () => context.push('/login?mode=register'),
                  child: Text(
                    'Hesap Oluştur',
                    style: TextStyle(
                      color: Colors.blue.shade300,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _FeatureItem({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Text(
          text,
          style: const TextStyle(color: Colors.white70),
        ),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final User? user;
  final Profile? profile;

  const _ProfileHeader({this.user, this.profile});

  @override
  Widget build(BuildContext context) {
    final displayName =
        profile?.displayName ?? user?.userMetadata?['full_name'] ?? 'Kullanıcı';

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // Avatar with gradient border
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade400, Colors.purple.shade400],
              ),
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: 36,
              backgroundColor: Colors.grey[850],
              backgroundImage: profile?.avatarUrl != null
                  ? NetworkImage(profile!.avatarUrl!)
                  : null,
              child: profile?.avatarUrl == null
                  ? Text(
                      displayName.substring(0, 1).toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.email_outlined, color: Colors.white54, size: 14),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        user?.email ?? '',
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                GlassChip(
                  label: 'Premium',
                  icon: Icons.star,
                  backgroundColor: Colors.amber.withOpacity(0.2),
                  textColor: Colors.amber,
                ),
              ],
            ),
          ),
          GlassButton(
            onPressed: () {
              // TODO: Edit profile
            },
            padding: const EdgeInsets.all(10),
            child: const Icon(Icons.edit_outlined,
                color: Colors.white70, size: 20),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 4),
      child: Row(
        children: [
          Icon(icon, color: Colors.white54, size: 18),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassPreferenceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _GlassPreferenceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 16,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.blue.shade300, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white38),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassToggleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _GlassToggleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 16,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: value
                    ? Colors.green.withOpacity(0.2)
                    : Colors.grey.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: value ? Colors.greenAccent : Colors.white54,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: Colors.greenAccent,
              activeTrackColor: Colors.green.withOpacity(0.5),
              inactiveThumbColor: Colors.white54,
              inactiveTrackColor: Colors.grey.withOpacity(0.3),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _GlassActionCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 16,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white70, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white38),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
