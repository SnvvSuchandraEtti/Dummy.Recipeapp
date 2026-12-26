import 'package:flutter_test/flutter_test.dart';
import 'package:provider_1/Models/data.dart';
import 'package:provider_1/Models/favoritesprovider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('FavoritesProvider filters by category, dietary flag, and saves favorites', () {
    final provider = FavoritesProvider();
    expect(provider.mealsForCategory('c1').length, 1);
    expect(provider.mealsForCategory('c1').first.title, 'Spaghetti with Tomato Sauce');

    provider.setVegan(true);
    expect(provider.mealsForCategory(null).every((m) => m.isVegan), isTrue);

    provider.toggleFavorite(meals.first);
    expect(provider.isFavorite(meals.first), isTrue);
    expect(provider.favorites.length, 1);

    provider.resetFilters();
    expect(provider.activeFilterCount, 0);
    provider.dispose();
  });
}
