import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Models/favoritesprovider.dart';

class FiltersScreen extends StatelessWidget {
  const FiltersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final favs = context.watch<FavoritesProvider>();
    final bool isWide = MediaQuery.sizeOf(context).width >= 860;
    final int matchCount = favs.mealsForCategory(null).length;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 36 : 16,
        vertical: isWide ? 24 : 16,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PREFERENCES',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Dietary & Time Filters',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$matchCount of 10 recipes currently match your preferences.',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: colors.outlineVariant),
                ),
                child: Column(
                  children: [
                    SwitchListTile.adaptive(
                      title: const Text('Gluten-free only'),
                      subtitle: const Text('Hide recipes containing gluten.'),
                      value: favs.glutenFreeOnly,
                      onChanged: favs.setGlutenFree,
                    ),
                    Divider(height: 1, color: colors.outlineVariant),
                    SwitchListTile.adaptive(
                      title: const Text('Vegan only'),
                      subtitle: const Text('Only plant-based recipes.'),
                      value: favs.veganOnly,
                      onChanged: favs.setVegan,
                    ),
                    Divider(height: 1, color: colors.outlineVariant),
                    SwitchListTile.adaptive(
                      title: const Text('Vegetarian only'),
                      subtitle: const Text('Exclude meat and seafood.'),
                      value: favs.vegetarianOnly,
                      onChanged: favs.setVegetarian,
                    ),
                    Divider(height: 1, color: colors.outlineVariant),
                    SwitchListTile.adaptive(
                      title: const Text('Lactose-free only'),
                      subtitle: const Text('Hide recipes with lactose.'),
                      value: favs.lactoseFreeOnly,
                      onChanged: favs.setLactoseFree,
                    ),
                    Divider(height: 1, color: colors.outlineVariant),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Maximum prep time',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                favs.maxDurationMinutes >= 240
                                    ? 'Any duration'
                                    : 'Up to ${favs.maxDurationMinutes} min',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: colors.primary,
                                ),
                              ),
                            ],
                          ),
                          Slider(
                            value: favs.maxDurationMinutes.toDouble(),
                            min: 10,
                            max: 240,
                            divisions: 23,
                            label: '${favs.maxDurationMinutes} min',
                            onChanged: (v) => favs.setMaxDuration(v.round()),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: favs.activeFilterCount == 0
                      ? null
                      : favs.resetFilters,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Reset all filters'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
