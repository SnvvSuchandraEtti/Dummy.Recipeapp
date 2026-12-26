import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'Models/favoritesprovider.dart';
import 'Screens/categories_screen.dart';
import 'Screens/favorites_screen.dart';
import 'Screens/filters_screen.dart';
import 'Screens/recipe_list_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final provider = FavoritesProvider()..loadState();
  runApp(LarderApp(provider: provider));
}

class LarderApp extends StatelessWidget {
  const LarderApp({super.key, this.provider});

  final FavoritesProvider? provider;

  ThemeData _buildTheme(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    const Color paprika = Color(0xFFB84A1E);
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: paprika,
      brightness: brightness,
      primary: isDark ? const Color(0xFFE97F52) : paprika,
      surface: isDark ? const Color(0xFF241F1C) : const Color(0xFFFFFFFF),
    ).copyWith(
      surfaceContainerLow:
          isDark ? const Color(0xFF1A1614) : const Color(0xFFFBF7F2),
      outlineVariant:
          isDark ? const Color(0xFF3A312C) : const Color(0xFFE8DFD3),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surfaceContainerLow,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: paprika.withValues(alpha: isDark ? 0.30 : 0.14),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: paprika.withValues(alpha: isDark ? 0.30 : 0.14),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<FavoritesProvider>(
      create: (_) => provider ?? FavoritesProvider(),
      child: Consumer<FavoritesProvider>(
        builder: (context, favs, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Larder — Everyday Recipe Browser',
            theme: _buildTheme(Brightness.light),
            darkTheme: _buildTheme(Brightness.dark),
            themeMode: favs.themeMode,
            home: const LarderShell(),
          );
        },
      ),
    );
  }
}

class LarderShell extends StatefulWidget {
  const LarderShell({super.key});

  @override
  State<LarderShell> createState() => _LarderShellState();
}

class _LarderShellState extends State<LarderShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final favs = context.watch<FavoritesProvider>();
    final bool isWide = MediaQuery.sizeOf(context).width >= 840;
    final bool isDark = favs.themeMode == ThemeMode.dark;

    final pages = [
      CategoriesScreen(onBrowseAll: () => setState(() => _index = 1)),
      const RecipeListScreen(title: 'All Recipes', embedded: true),
      FavoritesScreen(onExplore: () => setState(() => _index = 1)),
      const FiltersScreen(),
    ];

    final navItems = [
      (
        icon: Icons.grid_view_outlined,
        selectedIcon: Icons.grid_view_rounded,
        label: 'Categories',
        badge: 0,
      ),
      (
        icon: Icons.menu_book_outlined,
        selectedIcon: Icons.menu_book_rounded,
        label: 'Recipes',
        badge: 0,
      ),
      (
        icon: Icons.favorite_outline_rounded,
        selectedIcon: Icons.favorite_rounded,
        label: 'Saved',
        badge: favs.favorites.length,
      ),
      (
        icon: Icons.tune_outlined,
        selectedIcon: Icons.tune_rounded,
        label: 'Filters',
        badge: favs.activeFilterCount,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: const Color(0xFFB84A1E),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.restaurant_menu_rounded,
                size: 17,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Larder',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
            onPressed: favs.toggleThemeMode,
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
          const SizedBox(width: 6),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: colors.outlineVariant),
        ),
      ),
      body: isWide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final item in navItems)
                      NavigationRailDestination(
                        icon: Badge(
                          isLabelVisible: item.badge > 0,
                          label: Text('${item.badge}'),
                          child: Icon(item.icon),
                        ),
                        selectedIcon: Badge(
                          isLabelVisible: item.badge > 0,
                          label: Text('${item.badge}'),
                          child: Icon(item.selectedIcon),
                        ),
                        label: Text(item.label),
                      ),
                  ],
                ),
                VerticalDivider(width: 1, color: colors.outlineVariant),
                Expanded(child: pages[_index]),
              ],
            )
          : pages[_index],
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                for (final item in navItems)
                  NavigationDestination(
                    icon: Badge(
                      isLabelVisible: item.badge > 0,
                      label: Text('${item.badge}'),
                      child: Icon(item.icon),
                    ),
                    selectedIcon: Badge(
                      isLabelVisible: item.badge > 0,
                      label: Text('${item.badge}'),
                      child: Icon(item.selectedIcon),
                    ),
                    label: item.label,
                  ),
              ],
            ),
    );
  }
}
