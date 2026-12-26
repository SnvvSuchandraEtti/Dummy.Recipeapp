import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Models/data.dart';
import '../Models/favoritesprovider.dart';
import 'recipe_list_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({
    super.key,
    required this.onBrowseAll,
  });

  final VoidCallback onBrowseAll;

  static const Map<String, IconData> _icons = {
    'c1': Icons.local_pizza_outlined,
    'c2': Icons.bolt_rounded,
    'c3': Icons.lunch_dining_outlined,
    'c4': Icons.bakery_dining_outlined,
    'c5': Icons.spa_outlined,
    'c6': Icons.public_outlined,
    'c7': Icons.free_breakfast_outlined,
    'c8': Icons.ramen_dining_outlined,
    'c9': Icons.cake_outlined,
    'c10': Icons.wb_sunny_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final favs = context.watch<FavoritesProvider>();
    final bool isWide = MediaQuery.sizeOf(context).width >= 860;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 36 : 16,
        vertical: isWide ? 24 : 16,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1020),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 12,
                runSpacing: 10,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'COLLECTIONS',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Browse by Kitchen Style',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        favs.activeFilterCount > 0
                            ? 'Showing counts matching ${favs.activeFilterCount} active filter(s).'
                            : '10 curated categories with step-by-step recipes and checkable ingredients.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  FilledButton.tonalIcon(
                    onPressed: onBrowseAll,
                    icon: const Icon(Icons.menu_book_rounded, size: 18),
                    label: const Text('Browse all recipes'),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              LayoutBuilder(
                builder: (context, constraints) {
                  final int cols = constraints.maxWidth >= 820
                      ? 4
                      : (constraints.maxWidth >= 520 ? 3 : 2);
                  const double gap = 14;
                  final double width =
                      (constraints.maxWidth - gap * (cols - 1)) / cols;

                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: categories.map((cat) {
                      final count = favs.countForCategory(cat.id);
                      final tint = Color(cat.color);
                      final isDark = theme.brightness == Brightness.dark;
                      return SizedBox(
                        width: width,
                        child: Card(
                          elevation: 0,
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: BorderSide(color: colors.outlineVariant),
                          ),
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RecipeListScreen(
                                    categoryId: cat.id,
                                    title: cat.name,
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: tint.withValues(
                                        alpha: isDark ? 0.24 : 0.18,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      _icons[cat.id] ??
                                          Icons.restaurant_menu_rounded,
                                      color: isDark
                                          ? Colors.white
                                          : const Color(0xFF2C221E),
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    cat.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    count == 1 ? '1 recipe' : '$count recipes',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: count == 0
                                          ? colors.error
                                          : colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
