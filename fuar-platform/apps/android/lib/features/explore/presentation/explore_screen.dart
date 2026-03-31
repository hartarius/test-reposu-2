import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/providers.dart';
import '../../../shared/theme/glassmorphism.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(fairListProvider.notifier).loadFairs();
    });
  }

  @override
  Widget build(BuildContext context) {
    final fairListState = ref.watch(fairListProvider);
    final upcomingFairs = ref.watch(upcomingFairsProvider);
    final categories = ref.watch(categoriesProvider);

    return GlassScaffold(
      appBar: GlassAppBar(
        title: 'Fuarları Keşfet',
        leading: const SizedBox.shrink(),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Show notifications
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(upcomingFairsProvider);
          await ref.read(fairListProvider.notifier).refresh();
        },
        child: CustomScrollView(
          slivers: [
            // Featured section (yaklaşan ilk 5 fuar)
            SliverToBoxAdapter(
              child: upcomingFairs.when(
                data: (fairs) =>
                    _FeaturedSection(fairs: fairs.take(5).toList()),
                loading: () => const SizedBox(
                  height: 220,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => const SizedBox(height: 220),
              ),
            ),

            // Categories
            SliverToBoxAdapter(
              child: categories.when(
                data: (cats) => _CategoriesSection(categories: cats),
                loading: () => const SizedBox(height: 140),
                error: (e, _) => const SizedBox(height: 140),
              ),
            ),

            // Upcoming fairs header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Yaklaşan Fuarlar',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    if (fairListState.fairs.isNotEmpty)
                      GlassChip(
                        label: 'Tümünü Gör',
                        onTap: () {
                          // TODO: Navigate to full list
                        },
                      ),
                  ],
                ),
              ),
            ),

            // Fair list
            if (fairListState.isLoading && fairListState.fairs.isEmpty)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (fairListState.error != null && fairListState.fairs.isEmpty)
              SliverFillRemaining(
                child: _ErrorWidget(
                  message: fairListState.error!,
                  onRetry: () => ref.read(fairListProvider.notifier).refresh(),
                ),
              )
            else if (fairListState.fairs.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.event_busy,
                        size: 64,
                        color: Theme.of(context).colorScheme.outline,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Henüz fuar bulunamadı',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              )
            else
              NotificationListener<ScrollNotification>(
                onNotification: (scrollInfo) {
                  if (scrollInfo.metrics.pixels >=
                          scrollInfo.metrics.maxScrollExtent * 0.8 &&
                      fairListState.hasMore &&
                      !fairListState.isLoading) {
                    ref.read(fairListProvider.notifier).loadMore();
                  }
                  return false;
                },
                child: SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index >= fairListState.fairs.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        return _GlassFairCard(fair: fairListState.fairs[index]);
                      },
                      childCount: fairListState.fairs.length +
                          (fairListState.hasMore ? 1 : 0),
                    ),
                  ),
                ),
              ),

            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        ),
      ),
    );
  }
}

class _FeaturedSection extends StatelessWidget {
  final List<Fair> fairs;

  const _FeaturedSection({required this.fairs});

  @override
  Widget build(BuildContext context) {
    if (fairs.isEmpty) {
      return const SizedBox(height: 220);
    }

    return SizedBox(
      height: 220,
      child: PageView.builder(
        controller: PageController(viewportFraction: 0.88),
        itemCount: fairs.length,
        itemBuilder: (context, index) {
          final fair = fairs[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
            child: _FeaturedFairCard(fair: fair),
          );
        },
      ),
    );
  }
}

class _FeaturedFairCard extends StatelessWidget {
  final Fair fair;

  const _FeaturedFairCard({required this.fair});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 24,
      blur: GlassTheme.heavyBlur,
      shadows: GlassTheme.prominentShadow,
      onTap: () => context.push('/fair/${fair.slug}'),
      child: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SvgPicture.asset(
                'assets/images/fairs/${fair.slug}.svg',
                fit: BoxFit.cover,
                placeholderBuilder: (context) => Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        GlassTheme.primaryGradient[0].withOpacity(0.8),
                        GlassTheme.primaryGradient[1].withOpacity(0.9),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Gradient overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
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
          // Content
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date chip
                GlassChip(
                  label: _formatDateRange(fair.startDate, fair.endDate),
                  icon: Icons.calendar_today,
                ),
                const SizedBox(height: 12),
                Text(
                  fair.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on,
                        size: 16, color: Colors.white70),
                    const SizedBox(width: 4),
                    Text(
                      '${fair.city}, ${fair.countryCode}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateRange(DateTime start, DateTime end) {
    final startFormat = DateFormat('d MMM', 'tr');
    final endFormat = DateFormat('d MMM yyyy', 'tr');

    if (start.year == end.year && start.month == end.month) {
      return '${start.day}-${endFormat.format(end)}';
    }
    return '${startFormat.format(start)} - ${endFormat.format(end)}';
  }
}

class _CategoriesSection extends ConsumerWidget {
  final List<Category> categories;

  const _CategoriesSection({required this.categories});

  static const _categoryIcons = {
    'technology': Icons.computer,
    'textile': Icons.checkroom,
    'food': Icons.restaurant,
    'automotive': Icons.directions_car,
    'healthcare': Icons.local_hospital,
    'construction': Icons.construction,
    'agriculture': Icons.grass,
    'energy': Icons.bolt,
    'tourism': Icons.flight,
    'furniture': Icons.chair,
    'packaging': Icons.inventory_2,
    'machinery': Icons.precision_manufacturing,
    'beauty': Icons.spa,
    'electronics': Icons.devices,
    'logistics': Icons.local_shipping,
    'education': Icons.school,
    'security': Icons.security,
    'jewelry': Icons.diamond,
    'plastics': Icons.science,
    'printing': Icons.print,
  };

  static const _categoryColors = {
    'technology': Color(0xFF3B82F6),
    'textile': Color(0xFFEC4899),
    'food': Color(0xFFF97316),
    'automotive': Color(0xFF8B5CF6),
    'healthcare': Color(0xFF10B981),
    'construction': Color(0xFFF59E0B),
    'agriculture': Color(0xFF22C55E),
    'energy': Color(0xFFEAB308),
    'tourism': Color(0xFF06B6D4),
    'furniture': Color(0xFF78716C),
    'packaging': Color(0xFF6366F1),
    'machinery': Color(0xFF64748B),
    'beauty': Color(0xFFF472B6),
    'electronics': Color(0xFF0EA5E9),
    'logistics': Color(0xFF84CC16),
    'education': Color(0xFF8B5CF6),
    'security': Color(0xFFEF4444),
    'jewelry': Color(0xFFFBBF24),
    'plastics': Color(0xFF14B8A6),
    'printing': Color(0xFF6366F1),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Text(
            'Kategoriler',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final icon = _categoryIcons[category.slug] ?? Icons.category;
              final color =
                  _categoryColors[category.slug] ?? GlassTheme.primary;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _CategoryItem(
                  category: category,
                  icon: icon,
                  color: color,
                  onTap: () {
                    ref.read(fairListProvider.notifier).updateFilters(
                          FairFilters(categories: [category.slug]),
                        );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final Category category;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CategoryItem({
    required this.category,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      width: 80,
      borderRadius: 16,
      blur: GlassTheme.lightBlur,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withOpacity(0.8),
                  color,
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: GlassTheme.glowShadow(color),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            category.nameTr ?? category.nameEn,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _GlassFairCard extends ConsumerWidget {
  final Fair fair;

  const _GlassFairCard({required this.fair});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteIds = ref.watch(favoriteNotifierProvider);
    final isFavorite = favoriteIds.contains(fair.id);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: EdgeInsets.zero,
        onTap: () => context.push('/fair/${fair.slug}'),
        child: Row(
          children: [
            // Fair thumbnail
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
              child: SizedBox(
                width: 100,
                height: 100,
                child: SvgPicture.asset(
                  'assets/images/fairs/${fair.slug}.svg',
                  fit: BoxFit.cover,
                  placeholderBuilder: (context) => Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          GlassTheme.primaryGradient[0].withOpacity(0.6),
                          GlassTheme.primaryGradient[1].withOpacity(0.8),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Fair info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fair.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 14,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            _formatDateRange(fair.startDate, fair.endDate),
                            style: Theme.of(context).textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${fair.city}, ${fair.countryCode}',
                            style: Theme.of(context).textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Favorite button
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GlassContainer(
                borderRadius: 12,
                blur: GlassTheme.lightBlur,
                padding: const EdgeInsets.all(8),
                onTap: () async {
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
                child: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite
                      ? Colors.red
                      : Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateRange(DateTime start, DateTime end) {
    final startFormat = DateFormat('d MMM', 'tr');
    final endFormat = DateFormat('d MMM', 'tr');

    if (start.year == end.year && start.month == end.month) {
      return '${start.day}-${end.day} ${DateFormat('MMM', 'tr').format(end)}';
    }
    return '${startFormat.format(start)} - ${endFormat.format(end)}';
  }
}

class _ErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorWidget({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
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
            const SizedBox(height: 20),
            Text(
              'Bir hata oluştu',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GlassButton(
              onPressed: onRetry,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.refresh, color: Colors.white),
                  SizedBox(width: 8),
                  Text('Tekrar Dene'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
