import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Models/favoritesprovider.dart';
import '../Models/meals_model.dart';
import '../widgets/meal_image.dart';

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key, required this.meal});

  final Meal meal;

  String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final favs = context.watch<FavoritesProvider>();
    final isFav = favs.isFavorite(meal);
    final bool isWide = MediaQuery.sizeOf(context).width >= 820;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          meal.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Reset checkboxes',
            onPressed: () => favs.clearChecklist(meal.id),
            icon: const Icon(Icons.restart_alt_rounded),
          ),
          IconButton(
            tooltip: isFav ? 'Remove from saved' : 'Save recipe',
            onPressed: () {
              favs.toggleFavorite(meal);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isFav ? 'Removed from saved recipes' : 'Saved to favorites',
                  ),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            icon: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? const Color(0xFFB84A1E) : null,
            ),
          ),
          const SizedBox(width: 6),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: colors.outlineVariant),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isWide ? 36 : 16,
          vertical: isWide ? 24 : 16,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MealImage(
                  url: meal.imageUrl,
                  title: meal.title,
                  height: isWide ? 320 : 220,
                  borderRadius: BorderRadius.circular(20),
                ),
                const SizedBox(height: 20),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Text(
                      meal.title,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => favs.toggleFavorite(meal),
                      icon: Icon(
                        isFav
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 18,
                      ),
                      label: Text(isFav ? 'Saved' : 'Save recipe'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Meta badges (fixes hardcoded "simple" bug from original!)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _MetaChip(
                      icon: Icons.schedule_rounded,
                      label: '${meal.duration} min',
                    ),
                    _MetaChip(
                      icon: Icons.bar_chart_rounded,
                      label: _cap(meal.complexity),
                    ),
                    _MetaChip(
                      icon: Icons.payments_outlined,
                      label: _cap(meal.affordability),
                    ),
                    if (meal.isGlutenFree)
                      const _MetaChip(label: 'Gluten-Free', isHerb: true),
                    if (meal.isVegan)
                      const _MetaChip(label: 'Vegan', isHerb: true),
                    if (meal.isVegetarian)
                      const _MetaChip(label: 'Vegetarian', isHerb: true),
                    if (meal.isLactoseFree)
                      const _MetaChip(label: 'Lactose-Free', isHerb: true),
                  ],
                ),
                const SizedBox(height: 24),

                // Two-column layout on desktop
                LayoutBuilder(
                  builder: (context, constraints) {
                    final ingredientsCard = Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(color: colors.outlineVariant),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ingredients',
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Check off items as you gather them.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 10),
                            for (int i = 0; i < meal.ingredients.length; i++)
                              CheckboxListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                value: favs.isIngredientChecked(meal.id, i),
                                onChanged: (_) =>
                                    favs.toggleIngredient(meal.id, i),
                                title: Text(
                                  meal.ingredients[i],
                                  style: TextStyle(
                                    decoration:
                                        favs.isIngredientChecked(meal.id, i)
                                            ? TextDecoration.lineThrough
                                            : null,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );

                    final stepsCard = Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(color: colors.outlineVariant),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Steps to Prepare',
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Tap any step to mark it complete.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 12),
                            for (int i = 0; i < meal.steps.length; i++)
                              InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () => favs.toggleStep(meal.id, i),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                    horizontal: 4,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CircleAvatar(
                                        radius: 13,
                                        backgroundColor:
                                            favs.isStepDone(meal.id, i)
                                                ? const Color(0xFF4D7C0F)
                                                : colors.primary,
                                        foregroundColor: Colors.white,
                                        child: favs.isStepDone(meal.id, i)
                                            ? const Icon(Icons.check, size: 15)
                                            : Text(
                                                '${i + 1}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          meal.steps[i],
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                            height: 1.45,
                                            decoration:
                                                favs.isStepDone(meal.id, i)
                                                    ? TextDecoration.lineThrough
                                                    : null,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );

                    if (constraints.maxWidth >= 700) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 5, child: ingredientsCard),
                          const SizedBox(width: 16),
                          Expanded(flex: 7, child: stepsCard),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        ingredientsCard,
                        const SizedBox(height: 16),
                        stepsCard,
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    this.icon,
    required this.label,
    this.isHerb = false,
  });

  final IconData? icon;
  final String label;
  final bool isHerb;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isHerb
            ? const Color(0xFF4D7C0F).withValues(alpha: 0.14)
            : colors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isHerb
              ? const Color(0xFF4D7C0F).withValues(alpha: 0.4)
              : colors.outlineVariant,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: colors.onSurfaceVariant),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isHerb
                  ? (isDark ? const Color(0xFFA3E635) : const Color(0xFF3F6212))
                  : colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
