import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/models.dart';
import '../../../core/providers/providers.dart';
import '../../../shared/theme/glassmorphism.dart';

class FairDetailScreen extends ConsumerWidget {
  final String slug;

  const FairDetailScreen({
    super.key,
    required this.slug,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fairAsync = ref.watch(fairBySlugProvider(slug));

    return fairAsync.when(
      data: (fair) {
        if (fair == null) {
          return _NotFoundScreen();
        }
        return _FairDetailContent(fair: fair);
      },
      loading: () => _LoadingScreen(),
      error: (error, _) => _ErrorScreen(error: error.toString()),
    );
  }
}

class _FairDetailContent extends ConsumerWidget {
  final Fair fair;

  const _FairDetailContent({required this.fair});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteIds = ref.watch(favoriteNotifierProvider);
    final isFavorite = favoriteIds.contains(fair.id);
    final summaryAsync = ref.watch(fairSummaryProvider(fair));
    final size = MediaQuery.of(context).size;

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

          // Floating Orbs
          Positioned(
            top: -80,
            right: -80,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    GlassTheme.primary.withOpacity(0.4),
                    GlassTheme.primary.withOpacity(0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: size.height * 0.3,
            left: -100,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    GlassTheme.secondary.withOpacity(0.3),
                    GlassTheme.secondary.withOpacity(0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            right: 50,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    GlassTheme.accent.withOpacity(0.3),
                    GlassTheme.accent.withOpacity(0),
                  ],
                ),
              ),
            ),
          ),

          // Main Content
          CustomScrollView(
            slivers: [
              // Glass App Bar
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: GlassContainer(
                    borderRadius: 12,
                    blur: 10,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                      onPressed: () => context.pop(),
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: GlassContainer(
                      borderRadius: 12,
                      blur: 10,
                      child: IconButton(
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.red : Colors.white,
                          size: 20,
                        ),
                        onPressed: () async {
                          try {
                            await ref
                                .read(favoriteNotifierProvider.notifier)
                                .toggle(fair.id);
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                            }
                          }
                        },
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GlassContainer(
                      borderRadius: 12,
                      blur: 10,
                      child: IconButton(
                        icon: const Icon(Icons.share, size: 20),
                        onPressed: () {
                          // TODO: Share fair
                        },
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: _HeroSection(fair: fair),
                ),
              ),

              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title Card
                      _TitleCard(fair: fair),
                      const SizedBox(height: 16),

                      // Quick Stats Row
                      _QuickStatsRow(fair: fair),
                      const SizedBox(height: 16),

                      // Date & Location Cards
                      Row(
                        children: [
                          Expanded(
                            child: _GlassInfoCard(
                              icon: Icons.calendar_today,
                              iconColor: GlassTheme.accent,
                              title: 'Tarih',
                              content: _formatDateRange(
                                  fair.startDate, fair.endDate),
                              subtitle: _getDaysRemaining(fair.startDate),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _GlassInfoCard(
                              icon: Icons.location_on,
                              iconColor: GlassTheme.primary,
                              title: 'Konum',
                              content: fair.city,
                              subtitle: fair.countryCode,
                              onTap: fair.latitude != null &&
                                      fair.longitude != null
                                  ? () => _openMaps(fair.latitude!,
                                      fair.longitude!, fair.venue ?? fair.name)
                                  : null,
                            ),
                          ),
                        ],
                      ),

                      // Venue Card
                      if (fair.venue != null) ...[
                        const SizedBox(height: 12),
                        _GlassInfoCard(
                          icon: Icons.business,
                          iconColor: GlassTheme.secondary,
                          title: 'Mekan',
                          content: fair.venue!,
                          fullWidth: true,
                        ),
                      ],

                      // Categories
                      if (fair.categories.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        _SectionTitle(title: 'Kategoriler'),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: fair.categories
                              .map((cat) => GlassChip(
                                    label: _formatCategory(cat),
                                    icon: _getCategoryIcon(cat),
                                  ))
                              .toList(),
                        ),
                      ],

                      // AI Summary
                      const SizedBox(height: 24),
                      _AiSummaryCard(fair: fair, summaryAsync: summaryAsync),

                      // Description
                      if (fair.description != null &&
                          fair.description!.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        _DescriptionCard(description: fair.description!),
                      ],

                      // Action Buttons
                      const SizedBox(height: 32),
                      _ActionButtons(fair: fair, ref: ref),

                      // Source Info
                      const SizedBox(height: 24),
                      _SourceInfoCard(fair: fair),

                      const SizedBox(height: 100), // Bottom padding for nav bar
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDateRange(DateTime start, DateTime end) {
    final format = DateFormat('d MMM', 'tr');
    final yearFormat = DateFormat('yyyy');
    if (start.year == end.year && start.month == end.month) {
      return '${start.day}-${end.day} ${DateFormat('MMMM yyyy', 'tr').format(end)}';
    }
    return '${format.format(start)} - ${format.format(end)} ${yearFormat.format(end)}';
  }

  String _getDaysRemaining(DateTime startDate) {
    final now = DateTime.now();
    final days = startDate.difference(now).inDays;

    if (days < 0) {
      return 'Devam ediyor';
    } else if (days == 0) {
      return 'Bugün!';
    } else if (days == 1) {
      return 'Yarın!';
    } else if (days < 7) {
      return '$days gün kaldı';
    } else if (days < 30) {
      return '${(days / 7).floor()} hafta kaldı';
    } else {
      return '${(days / 30).floor()} ay kaldı';
    }
  }

  String _formatCategory(String cat) {
    return cat.replaceAll('-', ' ').split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');
  }

  IconData _getCategoryIcon(String cat) {
    switch (cat.toLowerCase()) {
      case 'technology':
        return Icons.memory;
      case 'automation':
        return Icons.precision_manufacturing;
      case 'industry':
        return Icons.factory;
      case 'automotive':
        return Icons.directions_car;
      case 'medical':
      case 'healthcare':
        return Icons.local_hospital;
      case 'food':
      case 'beverage':
        return Icons.restaurant;
      case 'construction':
        return Icons.construction;
      case 'textile':
      case 'fashion':
        return Icons.checkroom;
      case 'environment':
        return Icons.eco;
      default:
        return Icons.category;
    }
  }

  Future<void> _openMaps(double lat, double lng, String label) async {
    final uri = Uri.parse('https://maps.google.com/?q=$lat,$lng($label)');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// HERO SECTION
// ═══════════════════════════════════════════════════════════════════════════

class _HeroSection extends StatelessWidget {
  final Fair fair;

  const _HeroSection({required this.fair});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Background gradient
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                GlassTheme.primary.withOpacity(0.8),
                GlassTheme.secondary.withOpacity(0.6),
                Colors.transparent,
              ],
            ),
          ),
        ),

        // Logo if exists
        if (fair.logoUrl != null)
          Positioned.fill(
            child: Image.network(
              fair.logoUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox(),
            ),
          ),

        // Gradient overlay
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.7),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// TITLE CARD
// ═══════════════════════════════════════════════════════════════════════════

class _TitleCard extends StatelessWidget {
  final Fair fair;

  const _TitleCard({required this.fair});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      elevated: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  fair.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              if (fair.isVerified)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: GlassTheme.primaryGradient,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.verified,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _StatusBadge(status: fair.status, startDate: fair.startDate),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// QUICK STATS ROW
// ═══════════════════════════════════════════════════════════════════════════

class _QuickStatsRow extends StatelessWidget {
  final Fair fair;

  const _QuickStatsRow({required this.fair});

  @override
  Widget build(BuildContext context) {
    final duration = fair.endDate.difference(fair.startDate).inDays + 1;

    return Row(
      children: [
        Expanded(
          child: _QuickStatItem(
            icon: Icons.access_time,
            value: '$duration',
            label: 'Gün',
          ),
        ),
        Expanded(
          child: _QuickStatItem(
            icon: Icons.flag,
            value: fair.countryCode,
            label: 'Ülke',
          ),
        ),
        Expanded(
          child: _QuickStatItem(
            icon: Icons.category,
            value: '${fair.categories.length}',
            label: 'Kategori',
          ),
        ),
      ],
    );
  }
}

class _QuickStatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _QuickStatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 12,
      blur: 10,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          Icon(icon, color: GlassTheme.accent, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// GLASS INFO CARD
// ═══════════════════════════════════════════════════════════════════════════

class _GlassInfoCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String content;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool fullWidth;

  const _GlassInfoCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.content,
    this.subtitle,
    this.onTap,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  iconColor.withOpacity(0.3),
                  iconColor.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 12,
                      color: GlassTheme.accent,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(
              Icons.chevron_right,
              color: Colors.white.withOpacity(0.5),
            ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// SECTION TITLE
// ═══════════════════════════════════════════════════════════════════════════

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// STATUS BADGE
// ═══════════════════════════════════════════════════════════════════════════

class _StatusBadge extends StatelessWidget {
  final String status;
  final DateTime startDate;

  const _StatusBadge({required this.status, required this.startDate});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final daysUntil = startDate.difference(now).inDays;

    Color color;
    String text;
    IconData icon;
    List<Color> gradientColors;

    switch (status) {
      case 'cancelled':
        color = GlassTheme.error;
        text = 'İptal Edildi';
        icon = Icons.cancel;
        gradientColors = [GlassTheme.error, GlassTheme.error.withOpacity(0.7)];
        break;
      case 'postponed':
        color = GlassTheme.warning;
        text = 'Ertelendi';
        icon = Icons.schedule;
        gradientColors = [
          GlassTheme.warning,
          GlassTheme.warning.withOpacity(0.7)
        ];
        break;
      case 'completed':
        color = Colors.grey;
        text = 'Tamamlandı';
        icon = Icons.check_circle;
        gradientColors = [Colors.grey, Colors.grey.withOpacity(0.7)];
        break;
      default:
        if (daysUntil <= 0) {
          color = GlassTheme.success;
          text = 'Devam Ediyor';
          icon = Icons.play_circle;
          gradientColors = [
            GlassTheme.success,
            GlassTheme.success.withOpacity(0.7)
          ];
        } else if (daysUntil <= 7) {
          color = GlassTheme.error;
          text = 'Bu Hafta';
          icon = Icons.event;
          gradientColors = [
            GlassTheme.error,
            GlassTheme.warning,
          ];
        } else if (daysUntil <= 30) {
          color = GlassTheme.warning;
          text = 'Bu Ay';
          icon = Icons.event;
          gradientColors = [
            GlassTheme.warning,
            GlassTheme.warning.withOpacity(0.7)
          ];
        } else {
          color = GlassTheme.primary;
          text = 'Yaklaşıyor';
          icon = Icons.event;
          gradientColors = GlassTheme.primaryGradient;
        }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: gradientColors),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// AI SUMMARY CARD
// ═══════════════════════════════════════════════════════════════════════════

class _AiSummaryCard extends StatelessWidget {
  final Fair fair;
  final AsyncValue<AiSummary?> summaryAsync;

  const _AiSummaryCard({required this.fair, required this.summaryAsync});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: GlassTheme.accentGradient,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'AI Özeti',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: GlassTheme.accent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Gemini 2.0',
                  style: TextStyle(
                    fontSize: 10,
                    color: GlassTheme.accent,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          summaryAsync.when(
            data: (summary) {
              if (summary == null) {
                return Text(
                  'Özet henüz mevcut değil. Yapay zeka özeti hazırlanıyor...',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    summary.summary,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  if (summary.highlights.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: GlassTheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: GlassTheme.primary.withOpacity(0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.star,
                                color: GlassTheme.warning,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Öne Çıkanlar',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ...summary.highlights.map((h) => Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '•  ',
                                      style: TextStyle(
                                        color: GlassTheme.accent,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        h,
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.9),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )),
                        ],
                      ),
                    ),
                  ],
                  // Target Audience Section
                  if (summary.targetAudience.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: GlassTheme.secondary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: GlassTheme.secondary.withOpacity(0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.people,
                                color: GlassTheme.secondary,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Kimler İçin?',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: summary.targetAudience
                                .map(
                                  (audience) => Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          GlassTheme.secondary.withOpacity(0.3),
                                          GlassTheme.secondary.withOpacity(0.1),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      audience,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                  // AI Recommendation Section
                  if (summary.recommendation != null &&
                      summary.recommendation!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            GlassTheme.accent.withOpacity(0.2),
                            GlassTheme.accent.withOpacity(0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: GlassTheme.accent.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: GlassTheme.accent.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.lightbulb,
                              color: GlassTheme.accent,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'AI Tavsiyesi',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  summary.recommendation!,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
            loading: () => Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(GlassTheme.accent),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'AI özeti oluşturuluyor...',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            error: (_, __) => Row(
              children: [
                Icon(Icons.error_outline, color: GlassTheme.error, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Özet yüklenemedi',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// DESCRIPTION CARD
// ═══════════════════════════════════════════════════════════════════════════

class _DescriptionCard extends StatelessWidget {
  final String description;

  const _DescriptionCard({required this.description});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: 'Açıklama'),
        const SizedBox(height: 12),
        GlassCard(
          padding: const EdgeInsets.all(16),
          child: Text(
            description,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// ACTION BUTTONS
// ═══════════════════════════════════════════════════════════════════════════

class _ActionButtons extends StatelessWidget {
  final Fair fair;
  final WidgetRef ref;

  const _ActionButtons({required this.fair, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GlassButton(
            isPrimary: true,
            onPressed: fair.websiteUrl != null
                ? () => _openUrl(fair.websiteUrl!)
                : null,
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.open_in_new, size: 20),
                SizedBox(width: 8),
                Text('Web Sitesi'),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GlassButton(
            isPrimary: false,
            isOutlined: true,
            onPressed: () => _showReminderDialog(context),
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.notifications_outlined, size: 20),
                SizedBox(width: 8),
                Text('Hatırlat'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showReminderDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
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
              border: Border(
                top: BorderSide(
                  color: Colors.white.withOpacity(0.2),
                  width: 1,
                ),
              ),
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Hatırlatıcı Kur',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  _ReminderOption(
                    icon: Icons.today,
                    title: '1 gün önce',
                    subtitle: 'Fuar başlamadan 1 gün önce hatırlat',
                    onTap: () => _setReminder(context, 1),
                  ),
                  _ReminderOption(
                    icon: Icons.calendar_view_week,
                    title: '1 hafta önce',
                    subtitle: 'Fuar başlamadan 1 hafta önce hatırlat',
                    onTap: () => _setReminder(context, 7),
                  ),
                  _ReminderOption(
                    icon: Icons.calendar_month,
                    title: '1 ay önce',
                    subtitle: 'Fuar başlamadan 1 ay önce hatırlat',
                    onTap: () => _setReminder(context, 30),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _setReminder(BuildContext context, int daysBefore) async {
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
            content: const Text('Hatırlatıcı kuruldu!'),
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

// ═══════════════════════════════════════════════════════════════════════════
// SOURCE INFO CARD
// ═══════════════════════════════════════════════════════════════════════════

class _SourceInfoCard extends StatelessWidget {
  final Fair fair;

  const _SourceInfoCard({required this.fair});

  String _formatDate(DateTime date) {
    return DateFormat('d MMM yyyy', 'tr').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 12,
      blur: 10,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            size: 16,
            color: Colors.white.withOpacity(0.5),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Kaynak: ${fair.source} • Son güncelleme: ${_formatDate(fair.updatedAt ?? fair.createdAt ?? DateTime.now())}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// LOADING SCREEN
// ═══════════════════════════════════════════════════════════════════════════

class _LoadingScreen extends StatelessWidget {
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
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 60,
                height: 60,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(GlassTheme.accent),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Fuar yükleniyor...',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// ERROR SCREEN
// ═══════════════════════════════════════════════════════════════════════════

class _ErrorScreen extends StatelessWidget {
  final String error;

  const _ErrorScreen({required this.error});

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
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: GlassCard(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: GlassTheme.error.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.error_outline,
                      size: 48,
                      color: GlassTheme.error,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Bir hata oluştu',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    error,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  GlassButton(
                    isPrimary: true,
                    onPressed: () => context.pop(),
                    child: const Text('Geri Dön'),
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

// ═══════════════════════════════════════════════════════════════════════════
// NOT FOUND SCREEN
// ═══════════════════════════════════════════════════════════════════════════

class _NotFoundScreen extends StatelessWidget {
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
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: GlassCard(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: GlassTheme.primaryGradient,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.search_off,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Fuar bulunamadı',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Aradığınız fuar mevcut değil veya kaldırılmış olabilir.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  GlassButton(
                    isPrimary: true,
                    onPressed: () => context.go('/explore'),
                    child: const Text('Ana Sayfaya Dön'),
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
