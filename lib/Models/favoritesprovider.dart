import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';
import 'meals_model.dart';

class FavoritesProvider with ChangeNotifier {
  static const String _prefsKey = 'larder_state_v1';

  final Set<String> _favoriteIds = {};
  final Map<String, Set<int>> _checkedIngredients = {};
  final Map<String, Set<int>> _completedSteps = {};

  bool _glutenFreeOnly = false;
  bool _veganOnly = false;
  bool _vegetarianOnly = false;
  bool _lactoseFreeOnly = false;
  int _maxDurationMinutes = 240;
  String _searchQuery = '';
  ThemeMode _themeMode = ThemeMode.light;
  bool _disposed = false;

  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  bool get glutenFreeOnly => _glutenFreeOnly;
  bool get veganOnly => _veganOnly;
  bool get vegetarianOnly => _vegetarianOnly;
  bool get lactoseFreeOnly => _lactoseFreeOnly;
  int get maxDurationMinutes => _maxDurationMinutes;
  String get searchQuery => _searchQuery;
  ThemeMode get themeMode => _themeMode;

  int get activeFilterCount {
    int count = 0;
    if (_glutenFreeOnly) count++;
    if (_veganOnly) count++;
    if (_vegetarianOnly) count++;
    if (_lactoseFreeOnly) count++;
    if (_maxDurationMinutes < 240) count++;
    return count;
  }

  List<Meal> get favorites =>
      meals.where((m) => _favoriteIds.contains(m.id)).toList();

  bool matchesFilters(Meal meal) {
    if (_glutenFreeOnly && !meal.isGlutenFree) return false;
    if (_veganOnly && !meal.isVegan) return false;
    if (_vegetarianOnly && !meal.isVegetarian) return false;
    if (_lactoseFreeOnly && !meal.isLactoseFree) return false;
    if (meal.duration > _maxDurationMinutes) return false;
    return true;
  }

  List<Meal> mealsForCategory(String? categoryId, {String query = ''}) {
    final q = query.trim().toLowerCase();
    return meals.where((meal) {
      if (categoryId != null && !meal.categoryIds.contains(categoryId)) {
        return false;
      }
      if (!matchesFilters(meal)) return false;
      if (q.isEmpty) return true;
      final inTitle = meal.title.toLowerCase().contains(q);
      final inIng = meal.ingredients.any((i) => i.toLowerCase().contains(q));
      final inComp = meal.complexity.toLowerCase().contains(q);
      return inTitle || inIng || inComp;
    }).toList();
  }

  int countForCategory(String categoryId) {
    return mealsForCategory(categoryId).length;
  }

  bool isFavorite(Meal meal) => _favoriteIds.contains(meal.id);

  void toggleFavorite(Meal meal) {
    if (_favoriteIds.contains(meal.id)) {
      _favoriteIds.remove(meal.id);
    } else {
      _favoriteIds.add(meal.id);
    }
    _notify();
    _persist();
  }

  bool isIngredientChecked(String mealId, int index) {
    return _checkedIngredients[mealId]?.contains(index) ?? false;
  }

  void toggleIngredient(String mealId, int index) {
    final set = _checkedIngredients.putIfAbsent(mealId, () => <int>{});
    if (!set.remove(index)) set.add(index);
    _notify();
  }

  bool isStepDone(String mealId, int index) {
    return _completedSteps[mealId]?.contains(index) ?? false;
  }

  void toggleStep(String mealId, int index) {
    final set = _completedSteps.putIfAbsent(mealId, () => <int>{});
    if (!set.remove(index)) set.add(index);
    _notify();
  }

  void clearChecklist(String mealId) {
    _checkedIngredients.remove(mealId);
    _completedSteps.remove(mealId);
    _notify();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _notify();
  }

  void setGlutenFree(bool value) {
    _glutenFreeOnly = value;
    _notify();
    _persist();
  }

  void setVegan(bool value) {
    _veganOnly = value;
    _notify();
    _persist();
  }

  void setVegetarian(bool value) {
    _vegetarianOnly = value;
    _notify();
    _persist();
  }

  void setLactoseFree(bool value) {
    _lactoseFreeOnly = value;
    _notify();
    _persist();
  }

  void setMaxDuration(int minutes) {
    _maxDurationMinutes = minutes.clamp(10, 240);
    _notify();
    _persist();
  }

  void resetFilters() {
    _glutenFreeOnly = false;
    _veganOnly = false;
    _vegetarianOnly = false;
    _lactoseFreeOnly = false;
    _maxDurationMinutes = 240;
    _notify();
    _persist();
  }

  void toggleThemeMode() {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    _notify();
    _persist();
  }

  Future<void> loadState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;
      final favs = decoded['favorites'];
      if (favs is List) {
        _favoriteIds
          ..clear()
          ..addAll(favs.whereType<String>());
      }
      _glutenFreeOnly = decoded['gf'] as bool? ?? false;
      _veganOnly = decoded['vegan'] as bool? ?? false;
      _vegetarianOnly = decoded['veg'] as bool? ?? false;
      _lactoseFreeOnly = decoded['lf'] as bool? ?? false;
      _maxDurationMinutes =
          ((decoded['maxDur'] as num?)?.toInt() ?? 240).clamp(10, 240);
      _themeMode =
          (decoded['dark'] as bool? ?? false) ? ThemeMode.dark : ThemeMode.light;
      _notify();
    } catch (_) {
      // Continue in memory if storage is unavailable.
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _prefsKey,
        jsonEncode({
          'favorites': _favoriteIds.toList(),
          'gf': _glutenFreeOnly,
          'vegan': _veganOnly,
          'veg': _vegetarianOnly,
          'lf': _lactoseFreeOnly,
          'maxDur': _maxDurationMinutes,
          'dark': _themeMode == ThemeMode.dark,
        }),
      );
    } catch (_) {}
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
