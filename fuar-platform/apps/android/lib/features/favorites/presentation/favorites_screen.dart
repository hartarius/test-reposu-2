import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/models/models.dart';
import '../../../core/providers/providers.dart';
import '../../../shared/theme/glassmorphism.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuthenticated = ref.watch(isAuthenticatedProvider);
    final size = MediaQuery.of(context).size;

    if (!isAuthenticated) {
      return _NotLoggedInView();
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Gradient Background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: GlassTheme.darkBackgroundGradient,
              ),
            ),
          ),

          // Floating Orbs - More corporate and subtle colors
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    GlassTheme.primary.withOpacity(0.15),
                    GlassTheme.primary.withOpacity(0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: size.height * 0.2,
            right: -100,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    GlassTheme.accent.withOpacity(0.12),
                    GlassTheme.accent.withOpacity(0),
                  ],
                ),
              ),
            ),
          ),

          // Main Content
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.favorite,
                        color: Colors.red,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Favorilerim',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      GlassContainer(
                        borderRadius: 12,
                        blur: 10,
                        padding: const EdgeInsets.all(8),
                        onTap: () => _showSortOptions(context),
                        child: Icon(
                          Icons.sort,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),

                // Favorites List
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(favoriteFairsProvider);
                      await ref
                          .read(favoriteNotifierProvider.notifier)
                          .refresh();
                    },
                    child: _GlassFavoritesList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showSortOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(0.15),
                  Colors.white.withOpacity(0.05),
                ],
              ),
            ),
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom +
                    MediaQuery.of(context).padding.bottom +
                    16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Sırala',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  _SortOption(
                    icon: Icons.calendar_today,
                    title: 'Tarihe göre',
                    onTap: () => Navigator.pop(context),
                  ),
                  _SortOption(
                    icon: Icons.sort_by_alpha,
                    title: 'İsme göre',
                    onTap: () => Navigator.pop(context),
                  ),
                  _SortOption(
                    icon: Icons.access_time,
                    title: 'Eklenme sırasına göre',
                    onTap: () => Navigator.pop(context),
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

class _SortOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _SortOption({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotLoggedInView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: GlassTheme.darkBackgroundGradient,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: GlassCard(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.red.withOpacity(0.3),
                            Colors.red.withOpacity(0.1),
                          ],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.favorite_border,
                        size: 48,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Favorilerinizi görmek için\ngiriş yapın',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Fuarları favorilere ekleyerek takip edebilir ve hatırlatıcı kurabilirsiniz.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 32),
                    GlassButton(
                      isPrimary: true,
                      onPressed: () => context.push('/login'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 14,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.login),
                          SizedBox(width: 8),
                          Text('Giriş Yap'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassFavoritesList extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoriteFairsProvider);

    return favoritesAsync.when(
      data: (fairs) {
        if (fairs.isEmpty) {
          return _EmptyFavorites();
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: fairs.length + 1, // +1 for bottom padding
          itemBuilder: (context, index) {
            if (index == fairs.length) {
              return const SizedBox(height: 100);
            }
            return _GlassFavoriteCard(fair: fairs[index]);
          },
        );
      },
      loading: () => Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(GlassTheme.accent),
        ),
      ),
      error: (error, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: GlassCard(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48,
                  color: GlassTheme.error,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Favoriler yüklenemedi',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                GlassButton(
                  isPrimary: true,
                  onPressed: () => ref.invalidate(favoriteFairsProvider),
                  child: const Text('Tekrar Dene'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: GlassCard(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.favorite_border,
                  size: 48,
                  color: Colors.white.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Henüz favori fuarınız yok',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Fuarları keşfederken beğendiklerinizi favorilere ekleyin',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              GlassButton(
                isPrimary: false,
                onPressed: () {
                  // Navigate to explore
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.explore),
                    SizedBox(width: 8),
                    Text('Fuarları Keşfet'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassFavoriteCard extends ConsumerWidget {
  final Fair fair;

  const _GlassFavoriteCard({required this.fair});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final daysUntil = fair.startDate.difference(DateTime.now()).inDays;

    return Dismissible(
      key: Key('favorite_${fair.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: GlassTheme.error.withOpacity(0.3),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) => _showDeleteDialog(context),
      onDismissed: (direction) async {
        await ref.read(favoriteNotifierProvider.notifier).toggle(fair.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${fair.name} favorilerden çıkarıldı'),
              backgroundColor: GlassTheme.darkSurface,
              action: SnackBarAction(
                label: 'Geri Al',
                textColor: GlassTheme.accent,
                onPressed: () {
                  ref.read(favoriteNotifierProvider.notifier).toggle(fair.id);
                },
              ),
            ),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: GlassCard(
          padding: const EdgeInsets.all(16),
          onTap: () => context.push('/fair/${fair.slug}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      fair.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (fair.isVerified)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: GlassTheme.primaryGradient,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.verified,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Status badge and date
              Row(
                children: [
                  _DaysRemainingBadge(daysUntil: daysUntil),
                  const SizedBox(width: 12),
                  Icon(
                    Icons.calendar_today,
                    size: 14,
                    color: GlassTheme.accent,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      _formatDateRange(fair.startDate, fair.endDate),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Location
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 14,
                    color: GlassTheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      fair.venue != null
                          ? '${fair.venue}, ${fair.city}, ${fair.countryCode}'
                          : '${fair.city}, ${fair.countryCode}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: GlassContainer(
                      borderRadius: 10,
                      blur: 10,
                      onTap: () => _showReminderDialog(context, ref, fair),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_outlined,
                            size: 18,
                            color: GlassTheme.warning,
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Hatırlat',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (fair.websiteUrl != null)
                    Expanded(
                      child: GlassContainer(
                        borderRadius: 10,
                        blur: 10,
                        onTap: () {
                          // TODO: Open website
                        },
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.open_in_new,
                              size: 18,
                              color: GlassTheme.accent,
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Website',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  GlassContainer(
                    borderRadius: 10,
                    blur: 10,
                    onTap: () {
                      // TODO: Share
                    },
                    padding: const EdgeInsets.all(10),
                    child: Icon(
                      Icons.share,
                      size: 18,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool?> _showDeleteDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: GlassTheme.darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Favoriden Çıkar',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          '${fair.name} favorilerden çıkarılsın mı?',
          style: TextStyle(color: Colors.white.withOpacity(0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'İptal',
              style: TextStyle(color: Colors.white.withOpacity(0.7)),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: GlassTheme.error,
            ),
            child: const Text('Çıkar'),
          ),
        ],
      ),
    );
  }

  String _formatDateRange(DateTime start, DateTime end) {
    final format = DateFormat('d MMM yyyy', 'tr');
    return '${format.format(start)} - ${format.format(end)}';
  }

  void _showReminderDialog(BuildContext context, WidgetRef ref, Fair fair) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(0.15),
                  Colors.white.withOpacity(0.05),
                ],
              ),
            ),
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom +
                    MediaQuery.of(context).padding.bottom +
                    16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Hatırlatıcı Kur',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  _ReminderOption(
                    icon: Icons.today,
                    title: '1 gün önce',
                    subtitle: _formatReminderDate(fair.startDate, 1),
                    onTap: () => _setReminder(context, ref, fair, 1),
                  ),
                  _ReminderOption(
                    icon: Icons.calendar_view_week,
                    title: '1 hafta önce',
                    subtitle: _formatReminderDate(fair.startDate, 7),
                    onTap: () => _setReminder(context, ref, fair, 7),
                  ),
                  _ReminderOption(
                    icon: Icons.calendar_month,
                    title: '1 ay önce',
                    subtitle: _formatReminderDate(fair.startDate, 30),
                    onTap: () => _setReminder(context, ref, fair, 30),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatReminderDate(DateTime fairDate, int daysBefore) {
    final reminderDate = fairDate.subtract(Duration(days: daysBefore));
    return DateFormat('d MMMM yyyy', 'tr').format(reminderDate);
  }

  Future<void> _setReminder(
      BuildContext context, WidgetRef ref, Fair fair, int daysBefore) async {
    Navigator.pop(context);

    try {
      final reminderDate = fair.startDate.subtract(Duration(days: daysBefore));
      final reminderRepo = ref.read(reminderRepositoryProvider);
      await reminderRepo.createReminder(
        fairId: fair.id,
        remindAt: reminderDate,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Hatırlatıcı kuruldu: ${_formatReminderDate(fair.startDate, daysBefore)}'),
            backgroundColor: GlassTheme.success,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hatırlatıcı kurulamadı: $e'),
            backgroundColor: GlassTheme.error,
          ),
        );
      }
    }
  }
}

class _ReminderOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ReminderOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    GlassTheme.primary.withOpacity(0.3),
                    GlassTheme.primary.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: GlassTheme.primary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.white.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _DaysRemainingBadge extends StatelessWidget {
  final int daysUntil;

  const _DaysRemainingBadge({required this.daysUntil});

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;

    if (daysUntil <= 0) {
      color = GlassTheme.success;
      text = 'Devam Ediyor';
    } else if (daysUntil == 1) {
      color = GlassTheme.error;
      text = 'Yarın!';
    } else if (daysUntil <= 7) {
      color = GlassTheme.error;
      text = '$daysUntil gün kaldı';
    } else if (daysUntil <= 30) {
      color = GlassTheme.warning;
      text = '$daysUntil gün kaldı';
    } else {
      color = GlassTheme.primary;
      text = '$daysUntil gün kaldı';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.7)],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
