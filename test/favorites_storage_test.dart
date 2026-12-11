import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saffron_table/models/meal.dart';
import 'package:saffron_table/services/favorites_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('favorites are available after storage is loaded again', () async {
    final storage = FavoritesStorage();
    const savedMeal = Meal(
      id: '52772',
      name: 'Teriyaki Chicken Casserole',
      imageUrl: 'https://example.com/meal.jpg',
      category: 'Chicken',
      area: 'Japanese',
      ingredients: [
        Ingredient(name: 'soy sauce', measure: '3/4 cup'),
      ],
    );

    await storage.saveFavorites([savedMeal]);
    final loadedFavorites = await FavoritesStorage().loadFavorites();

    expect(loadedFavorites, hasLength(1));
    expect(loadedFavorites.single.id, savedMeal.id);
    expect(
        loadedFavorites.single.ingredients.single.label, '3/4 cup soy sauce');
  });
}
