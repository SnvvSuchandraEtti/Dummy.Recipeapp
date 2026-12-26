import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Models/favoritesprovider.dart';
import '../widgets/meal_card.dart';
import 'recipe_detail_screen.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({
    super.key,
    this.categoryId,
    required this.title,
    this.embedded = false,
  });

  final String? categoryId;
  final String title;
  final bool embedded;

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _localQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final favs = context.watch<FavoritesProvider>();
    final items = favs.mealsForCategory(widget.categoryId, query: _localQuery);
    final bool isWide = MediaQuery.sizeOf(context).width >= 860;

    final body = SingleChildScrollView(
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
              if (widget.embedded) ...[
                Text(
                  'ALL RECIPES',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.title,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Search & quick reset bar
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _localQuery = v),
                      decoration: InputDecoration(
                        hintText: 'Search title, ingredient, or difficulty',
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        suffixIcon: _localQuery.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _localQuery = '');
                                },
                                icon: const Icon(Icons.close_rounded, size: 18),
                              ),
                        filled: true,
                        fillColor: colors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: colors.outlineVariant),
                        ),
                      ),
                    ),
                  ),
                  if (favs.activeFilterCount > 0) ...[
                    const SizedBox(width: 10),
                    ActionChip(
                      avatar: const Icon(Icons.filter_alt_off_outlined, size: 16),
                      label: Text('Clear ${favs.activeFilterCount} filter(s)'),
                      onPressed: favs.resetFilters,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Text(
                items.length == 1
                    ? '1 matching recipe'
                    : '${items.length} matching recipes',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),

              if (items.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.no_meals_outlined,
                        size: 40,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No recipes match right now',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Try clearing your search term or relaxing dietary and prep-time filters.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _localQuery = '');
                          favs.resetFilters();
                        },
                        child: const Text('Reset search & filters'),
                      ),
                    ],
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final int cols = constraints.maxWidth >= 820
                        ? 3
                        : (constraints.maxWidth >= 520 ? 2 : 1);
                    const double gap = 16;
                    final double width =
                        (constraints.maxWidth - gap * (cols - 1)) / cols;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: items.map((meal) {
                        return SizedBox(
                          width: width,
                          child: MealCard(
                            meal: meal,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      RecipeDetailScreen(meal: meal),
                                ),
                              );
                            },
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

    if (widget.embedded) return body;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: colors.outlineVariant),
        ),
      ),
      body: body,
    );
  }
}
