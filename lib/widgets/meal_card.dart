import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Models/favoritesprovider.dart';
import '../Models/meals_model.dart';
import 'meal_image.dart';

class MealCard extends StatelessWidget {
  const MealCard({
    super.key,
    required this.meal,
    required this.onTap,
  });

  final Meal meal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final favs = context.watch<FavoritesProvider>();
    final isFav = favs.isFavorite(meal);

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                MealImage(
                  url: meal.imageUrl,
                  title: meal.title,
                  height: 170,
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Material(
                    color: colors.surface.withValues(alpha: 0.92),
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: isFav ? 'Remove from saved' : 'Save recipe',
                      onPressed: () => favs.toggleFavorite(meal),
                      icon: Icon(
                        isFav
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isFav
                            ? const Color(0xFFB84A1E)
                            : colors.onSurface,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  bottom: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2C221E).withValues(alpha: 0.86),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${meal.duration} min',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _SmallPill(
                        label: _capitalize(meal.complexity),
                        icon: Icons.bar_chart_rounded,
                      ),
                      _SmallPill(
                        label: _capitalize(meal.affordability),
                        icon: Icons.payments_outlined,
                      ),
                      if (meal.isVegan)
                        const _SmallPill(label: 'Vegan', isHerb: true)
                      else if (meal.isVegetarian)
                        const _SmallPill(label: 'Vegetarian', isHerb: true),
                      if (meal.isGlutenFree)
                        const _SmallPill(label: 'GF', isHerb: true),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }
}

class _SmallPill extends StatelessWidget {
  const _SmallPill({
    required this.label,
    this.icon,
    this.isHerb = false,
  });

  final String label;
  final IconData? icon;
  final bool isHerb;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bg = isHerb
        ? const Color(0xFF4D7C0F).withValues(alpha: 0.14)
        : colors.surfaceContainerLow;
    final fg = isHerb ? const Color(0xFF3F6212) : colors.onSurfaceVariant;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isHerb && isDark ? const Color(0xFFA3E635) : fg,
            ),
          ),
        ],
      ),
    );
  }
}
