# Saffron Table

A simple, warm-toned Flutter recipe explorer for a university mobile-app design
project. Browse meal categories, search recipes, read ingredients and cooking
instructions, and keep favorite recipes saved on the device.

## Features

- Browse TheMealDB categories and meals in each category.
- Search meals by name, with a clear no-results state.
- Open full recipe details, including area, ingredients, measures, and method.
- Save and remove favorites; saved recipes persist using `shared_preferences`.
- Three-tab bottom navigation for Explore, Search, and Saved.
- Loading, retry, and readable error states for network requests.
- About page and a custom forest-green, saffron, and cream theme.

No optional extensions are included.

## Requirements

- Flutter 3.50.2 (Dart 3.14.2)
- An Android or iOS emulator (or a connected device)
- Internet access for TheMealDB

The Android and iOS runner folders are included. Internet access is enabled in
the Android manifest. Fetch packages and run the app:

```sh
flutter pub get
flutter run
```

The launcher label is set to **Saffron Table** on Android and iOS.

## Project layout

```text
lib/
  main.dart
  models/
    category.dart
    meal.dart
  screens/
    about_screen.dart
    favorites_screen.dart
    home_screen.dart
    meal_detail_screen.dart
    meal_list_screen.dart
    search_screen.dart
  services/
    favorites_storage.dart
    meal_api.dart
  widgets/
    app_network_image.dart
    app_state_view.dart
    meal_card.dart
  theme.dart
test/
  models_test.dart
    widget_test.dart
```

All network calls are in `MealApi`. `Category` and `Meal` parse API JSON into
typed objects. Favorites are serialized as meal data in local preferences so
the saved list remains visible between launches.

## API

This educational app uses TheMealDB's public test key (`1`):

- Categories: `categories.php`
- Meals in a category: `filter.php?c=<category>`
- Full meal details: `lookup.php?i=<meal-id>`
- Search by name: `search.php?s=<meal-name>`

The service handles the API's `meals: null` empty-result response. The `Meal`
model reads up to 20 ingredient/measure pairs and ignores blank ingredients.
See the [TheMealDB API guide](https://themealdb.com/docs_api_guide.php).

## Personalize before submission

1. The About screen is personalized with the name **Naresh Barsaula**. Add your
   student ID in `lib/screens/about_screen.dart`.
2. Replace the profile icon there with your own photo asset if you want to show
   a photo.
3. Flutter version used: **Flutter 3.50.2, Dart 3.14.2.**
4. Run the app and add at least three genuine emulator screenshots to this
   README (Explore, recipe details, and Saved are suggested).

The remaining submission items are your student ID and three emulator
screenshots. Do not submit while these personalization items are still pending.

## Tests

```sh
flutter test
```
