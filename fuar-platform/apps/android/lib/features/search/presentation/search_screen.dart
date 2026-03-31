import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/providers.dart';
import '../../../shared/theme/glassmorphism.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  bool _showAiSearch = true;

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aiSearchState = ref.watch(aiSearchProvider);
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
            top: 100,
            right: -50,
            child: Container(
              width: 200,
              height: 200,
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
          Positioned(
            bottom: size.height * 0.4,
            left: -80,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    GlassTheme.primary.withOpacity(0.3),
                    GlassTheme.primary.withOpacity(0),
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
                      const Text(
                        'Fuar Ara',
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
                        child: Icon(
                          Icons.tune,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),

                // Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _GlassSearchBar(
                    controller: _searchController,
                    focusNode: _focusNode,
                    showAiSearch: _showAiSearch,
                    onAiToggle: () {
                      setState(() {
                        _showAiSearch = !_showAiSearch;
                      });
                    },
                    onClear: () {
                      _searchController.clear();
                      ref.read(aiSearchProvider.notifier).clear();
                      setState(() {});
                    },
                    onChanged: (value) {
                      setState(() {});
                    },
                    onSubmitted: (value) {
                      _performSearch(value);
                    },
                  ),
                ),

                // AI Mode Indicator
                if (_showAiSearch) ...[
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GlassContainer(
                      borderRadius: 12,
                      blur: 10,
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: GlassTheme.accentGradient,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.auto_awesome,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'AI modunda doğal dil ile arama yapabilirsiniz',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // Quick Filters
                _GlassQuickFilters(
                  onFilterTap: (filter) {
                    _searchController.text = filter;
                    _performSearch(filter);
                  },
                ),

                const SizedBox(height: 16),

                // Results or suggestions
                Expanded(
                  child: aiSearchState.isLoading
                      ? _LoadingWidget()
                      : aiSearchState.error != null
                          ? _GlassErrorWidget(
                              message: aiSearchState.error!,
                              onRetry: () =>
                                  _performSearch(_searchController.text),
                            )
                          : aiSearchState.fairs.isNotEmpty
                              ? _GlassSearchResults(
                                  fairs: aiSearchState.fairs,
                                  interpretation:
                                      aiSearchState.result?.interpretation,
                                )
                              : _searchController.text.isEmpty
                                  ? _GlassRecentSearches(
                                      onSearchTap: (query) {
                                        _searchController.text = query;
                                        _performSearch(query);
                                      },
                                    )
                                  : const _GlassEmptyResults(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _performSearch(String query) {
    if (query.isEmpty) return;
    _focusNode.unfocus();

    if (_showAiSearch) {
      ref.read(aiSearchProvider.notifier).search(query);
    } else {
      ref.read(fairListProvider.notifier).updateFilters(
            FairFilters(query: query),
          );
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// GLASS SEARCH BAR
// ═══════════════════════════════════════════════════════════════════════════

class _GlassSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool showAiSearch;
  final VoidCallback onAiToggle;
  final VoidCallback onClear;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  const _GlassSearchBar({
    required this.controller,
    required this.focusNode,
    required this.showAiSearch,
    required this.onAiToggle,
    required this.onClear,
    required this.onChanged,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 16,
      blur: 15,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Icon(
            Icons.search,
            color: Colors.white.withOpacity(0.6),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: showAiSearch
                    ? 'Örn: "Almanya\'da Nisan ayında tekstil fuarları"'
                    : 'Fuar adı, şehir veya kategori...',
                hintStyle: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 14,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
            ),
          ),
          if (controller.text.isNotEmpty)
            IconButton(
              icon: Icon(
                Icons.clear,
                color: Colors.white.withOpacity(0.6),
                size: 20,
              ),
              onPressed: onClear,
            ),
          Container(
            height: 24,
            width: 1,
            color: Colors.white.withOpacity(0.2),
            margin: const EdgeInsets.symmetric(horizontal: 8),
          ),
          GestureDetector(
            onTap: onAiToggle,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: showAiSearch
                    ? const LinearGradient(colors: GlassTheme.accentGradient)
                    : null,
                color: showAiSearch ? null : Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.auto_awesome,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// GLASS QUICK FILTERS
// ═══════════════════════════════════════════════════════════════════════════

class _GlassQuickFilters extends StatelessWidget {
  final Function(String) onFilterTap;

  const _GlassQuickFilters({required this.onFilterTap});

  @override
  Widget build(BuildContext context) {
    final filters = [
      ('Bu Hafta', 'bu hafta başlayacak fuarlar', Icons.today),
      ('Bu Ay', 'bu ay içindeki fuarlar', Icons.calendar_month),
      ('Türkiye', 'Türkiye\'deki fuarlar', Icons.flag),
      ('Avrupa', 'Avrupa\'daki fuarlar', Icons.euro),
      ('Teknoloji', 'teknoloji fuarları', Icons.memory),
      ('Tekstil', 'tekstil ve moda fuarları', Icons.checkroom),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: filters.map((filter) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GlassChip(
              label: filter.$1,
              icon: filter.$3,
              onTap: () => onFilterTap(filter.$2),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// GLASS RECENT SEARCHES
// ═══════════════════════════════════════════════════════════════════════════

class _GlassRecentSearches extends StatelessWidget {
  final Function(String) onSearchTap;

  const _GlassRecentSearches({required this.onSearchTap});

  final recentSearches = const [
    'Teknoloji fuarları',
    'İstanbul\'daki fuarlar',
    'Tekstil ve moda',
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Recent Searches
        _SectionHeader(title: 'Son Aramalar', icon: Icons.history),
        const SizedBox(height: 12),
        GlassCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: recentSearches.asMap().entries.map((entry) {
              final isLast = entry.key == recentSearches.length - 1;
              return Column(
                children: [
                  _SearchListTile(
                    icon: Icons.history,
                    title: entry.value,
                    onTap: () => onSearchTap(entry.value),
                  ),
                  if (!isLast)
                    Divider(
                      height: 1,
                      color: Colors.white.withOpacity(0.1),
                      indent: 56,
                    ),
                ],
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 24),

        // Popular Searches
        _SectionHeader(title: 'Popüler Aramalar', icon: Icons.trending_up),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _PopularGlassChip(
              label: 'CES 2027',
              onTap: () => onSearchTap('CES 2027'),
            ),
            _PopularGlassChip(
              label: 'MWC Barcelona',
              onTap: () => onSearchTap('MWC Barcelona'),
            ),
            _PopularGlassChip(
              label: 'Hannover Messe',
              onTap: () => onSearchTap('Hannover Messe endüstri fuarı'),
            ),
            _PopularGlassChip(
              label: 'IFAT',
              onTap: () => onSearchTap('IFAT çevre teknolojileri'),
            ),
            _PopularGlassChip(
              label: 'Automechanika',
              onTap: () => onSearchTap('Automechanika otomotiv'),
            ),
          ],
        ),

        const SizedBox(height: 24),

        // AI Example Queries
        _SectionHeader(title: 'Örnek AI Aramaları', icon: Icons.auto_awesome),
        const SizedBox(height: 12),
        _ExampleQueryGlassCard(
          query: 'Almanya\'da Mayıs ayında yapılacak teknoloji fuarları',
          onTap: onSearchTap,
        ),
        _ExampleQueryGlassCard(
          query: 'Türkiye\'de tekstil ve moda sektöründeki fuarlar',
          onTap: onSearchTap,
        ),
        _ExampleQueryGlassCard(
          query: 'Dubai\'de bu yıl yapılacak inşaat fuarları',
          onTap: onSearchTap,
        ),

        const SizedBox(height: 100), // Bottom padding
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: GlassTheme.accent),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _SearchListTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _SearchListTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.white.withOpacity(0.5)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white),
              ),
            ),
            Icon(
              Icons.north_west,
              size: 16,
              color: Colors.white.withOpacity(0.3),
            ),
          ],
        ),
      ),
    );
  }
}

class _PopularGlassChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PopularGlassChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 20,
      blur: 10,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.trending_up,
            size: 14,
            color: GlassTheme.success,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExampleQueryGlassCard extends StatelessWidget {
  final String query;
  final Function(String) onTap;

  const _ExampleQueryGlassCard({required this.query, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        padding: const EdgeInsets.all(12),
        onTap: () => onTap(query),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: GlassTheme.accentGradient,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                query,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: Colors.white.withOpacity(0.4),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// GLASS SEARCH RESULTS
// ═══════════════════════════════════════════════════════════════════════════

class _GlassSearchResults extends ConsumerWidget {
  final List<Fair> fairs;
  final String? interpretation;

  const _GlassSearchResults({
    required this.fairs,
    this.interpretation,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // AI interpretation
        if (interpretation != null) ...[
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: GlassTheme.secondaryGradient,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.psychology,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Yorumu',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.6),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        interpretation!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Results count
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: GlassTheme.primaryGradient,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${fairs.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'fuar bulundu',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Fair cards
        ...fairs.map((fair) => _GlassFairResultCard(fair: fair)),

        const SizedBox(height: 100), // Bottom padding
      ],
    );
  }
}

class _GlassFairResultCard extends ConsumerWidget {
  final Fair fair;

  const _GlassFairResultCard({required this.fair});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteIds = ref.watch(favoriteNotifierProvider);
    final isFavorite = favoriteIds.contains(fair.id);

    return Padding(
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
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                GlassContainer(
                  borderRadius: 10,
                  blur: 10,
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
                    size: 20,
                    color: isFavorite ? Colors.red : Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 14,
                  color: GlassTheme.accent,
                ),
                const SizedBox(width: 6),
                Text(
                  _formatDateRange(fair.startDate, fair.endDate),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(
                  Icons.location_on,
                  size: 14,
                  color: GlassTheme.primary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${fair.city}, ${fair.countryCode}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (fair.categories.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: fair.categories.take(3).map((cat) {
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      cat,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 11,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDateRange(DateTime start, DateTime end) {
    final format = DateFormat('d MMM yyyy', 'tr');
    return '${format.format(start)} - ${format.format(end)}';
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// GLASS EMPTY RESULTS
// ═══════════════════════════════════════════════════════════════════════════

class _GlassEmptyResults extends StatelessWidget {
  const _GlassEmptyResults();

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
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.search_off,
                  size: 48,
                  color: Colors.white.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Sonuç bulunamadı',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Farklı anahtar kelimeler deneyebilirsiniz',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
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
// LOADING WIDGET
// ═══════════════════════════════════════════════════════════════════════════

class _LoadingWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 50,
            height: 50,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(GlassTheme.accent),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'AI arama yapılıyor...',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// GLASS ERROR WIDGET
// ═══════════════════════════════════════════════════════════════════════════

class _GlassErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _GlassErrorWidget({required this.message, required this.onRetry});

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
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              GlassButton(
                isPrimary: true,
                onPressed: onRetry,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.refresh, size: 18),
                    SizedBox(width: 8),
                    Text('Tekrar Dene'),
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
