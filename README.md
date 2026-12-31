<p align="center">
  <img src="screenshots/hero-banner.svg" alt="Larder — Flutter Recipe Browser" width="100%" />
</p>

# Larder (`Dummy.Recipeapp`)

An everyday Flutter recipe browser with Provider state management, category & dietary filtering, live search, checkable ingredients and steps, and local favorites persistence.

**Type:** App (Flutter / Dart)

![Larder All Recipes grid at 1440px](screenshots/after-recipes-1440.png)

<details>
<summary>More screenshots (dark mode, detail view, categories, and mobile)</summary>

| Dark mode recipes (1440px) | Recipe detail (1440px) | Categories (1440px) | Mobile (375px) |
| --- | --- | --- | --- |
| ![Dark mode](screenshots/after-recipes-dark-1440.png) | ![Detail](screenshots/after-detail-1440.png) | ![Categories](screenshots/after-categories-1440.png) | ![Mobile](screenshots/after-mobile-375.png) |

</details>

## What it does

Completes an unfinished Flutter `provider` recipe app. Previously it lacked platform folders, declared missing assets, ignored category filters, had empty favorite stubs, and carried ~280 lines of commented-out unrelated code. Larder fixes those issues and turns the 10-recipe dataset into a responsive light/dark recipe browser.

## Features

- **Real category filtering**: 10 kitchen collections showing live counts matching your active dietary and prep-time filters; tapping a category displays only recipes in that category.
- **All Recipes & search**: Browse all 10 recipes with instant filtering by title, ingredient, or difficulty, plus a clear empty state.
- **Interactive recipe detail**: Hero photo with graceful loading/offline fallback, real `duration`, `complexity`, and `affordability` badges (fixes the hardcoded `"simple"` label), dietary pills, **checkable ingredients** (shopping prep), and **tap-to-complete cooking steps** with a reset button.
- **Persistent Favorites (`Saved` tab)**: Heart toggles work across every card and detail screen, persisted locally via `shared_preferences`.
- **Dietary & prep-time filters**: Toggle `Gluten-Free`, `Vegan`, `Vegetarian`, `Lactose-Free`, and max prep time (`10`–`240 min`) with live matching count.
- **Responsive light & dark themes**: Navigation rail on desktop (`≥ 840px`), bottom bar on mobile (`< 840px`), custom SVG favicon.

## Tech used

- Flutter 3 / Dart 3 (`Material 3`)
- `provider` for state management
- `shared_preferences` for local favorites, filters, and theme persistence

## Credits

The 10 sample recipes, categories, and Wikimedia Commons / Pixabay photo URLs come from the original `lib/Models/data.dart` (classic Flutter DeliMeals sample dataset). All original code remains recoverable at Git tag `original-before-upgrade`.

## Project structure

```text
lib/
  main.dart                          App entry point, warm culinary Material 3 themes, responsive shell
  Models/categories_model.dart       Category model
  Models/meals_model.dart            Meal model
  Models/data.dart                   10 categories and 10 recipes (fixed broken Wikimedia thumbnail URL)
  Models/favoritesprovider.dart      Provider managing favorites, search, filters, checklists, theme
  widgets/meal_image.dart            Image.network wrapper with loading indicator & fallback card
  widgets/meal_card.dart             Recipe card with duration pill, dietary tags, and favorite button
  Screens/categories_screen.dart     Category grid with live filtered counts
  Screens/recipe_list_screen.dart    Filtered/searchable recipe grid and empty state
  Screens/recipe_detail_screen.dart  Detail page with checkable ingredients & step tracker
  Screens/favorites_screen.dart      Saved recipes view and empty state
  Screens/filters_screen.dart        Dietary switches and max prep-time slider
test/widget_test.dart                Unit test for category filtering, dietary flags, and favorites
web/                                 Flutter web target, manifest, and custom SVG favicon
screenshots/                         Verified screenshots at 1440px (light/dark) and 375px
```

## How to run it

Prerequisites: Flutter SDK (`>= 3.4.0` Dart SDK) and Chrome (for web).

```bash
git clone https://github.com/SnvvSuchandraEtti/Dummy.Recipeapp.git
cd Dummy.Recipeapp
flutter pub get
flutter run -d chrome
```

Static analysis and debug web build:

```bash
flutter analyze
flutter build web --debug --no-wasm-dry-run
```

## What was improved

| Area | Original (`original-before-upgrade`) | Upgraded (`Larder`) |
| --- | --- | --- |
| Runnability | Missing `web/`/`android/`/`ios/` folders, missing `pubspec.lock`, 15 missing `assets/` entries in `pubspec.yaml`, deprecated `useInheritedMediaQuery` | Clean `pubspec.yaml`, full `web/` target, `flutter analyze` passes with **0 issues**, **10/10** photos load HTTP 200 |
| Filtering & state | `RecipeListScreen` ignored `topic` and showed all 10 meals; every favorite button was an empty stub | Real category filtering, search, dietary/time filters, persistent favorites via `Provider` + `shared_preferences` |
| Detail screen | Hardcoded `"simple"` label; unguarded `NetworkImage` | Real affordability/complexity/duration/dietary chips, checkable ingredients & steps, safe fallback card |
| Dead code & docs | ~280 lines of commented-out unrelated code in `main.dart`; mojibake (`Â·`) in README | Modular clean files, custom favicon, screenshots, and full README |

## Known limitations

- On the Windows verification machine used during this upgrade, Windows Application Control blocked `impellerc.exe` (release web shader compilation) and `flutter_tester.exe` (`flutter test`). `flutter analyze` passed with zero issues, `flutter build web --debug --no-wasm-dry-run` succeeded, and all screens, filters, images, light/dark modes, and `375px` mobile layout were verified in Chrome with zero console errors.
- Recipe `m1` uses the full-size original Wikimedia Commons image (its `800px` thumbnail returned HTTP 400), which takes a couple seconds to decode on first load.
- Favorites, filters, and checklist state are stored locally on device/browser only.
