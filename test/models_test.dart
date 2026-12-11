import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:saffron_table/models/meal.dart';
import 'package:saffron_table/services/meal_api.dart';

void main() {
  group('Meal.fromJson', () {
    test('keeps only non-empty ingredients and measures', () {
      final meal = Meal.fromJson({
        'idMeal': '52772',
        'strMeal': 'Teriyaki Chicken Casserole',
        'strIngredient1': 'soy sauce',
        'strMeasure1': '3/4 cup',
        'strIngredient2': ' ',
        'strMeasure2': '1 cup',
        'strIngredient3': 'water',
        'strMeasure3': null,
      });

      expect(meal.id, '52772');
      expect(meal.ingredients.map((item) => item.label).toList(), [
        '3/4 cup soy sauce',
        'water',
      ]);
    });

    test('supports saved-meal round trips', () {
      final original = Meal.fromJson({
        'idMeal': '1',
        'strMeal': 'Soup',
        'strMealThumb': 'https://example.com/soup.jpg',
        'strIngredient1': 'tomato',
        'strMeasure1': '2',
      });

      final restored = Meal.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.imageUrl, original.imageUrl);
      expect(restored.ingredients.single.label, '2 tomato');
    });
  });

  test('treats a null meals response as an empty search result', () async {
    final api = MealApi(
      client: MockClient(
        (_) async => http.Response('{"meals":null}', 200),
      ),
    );

    expect(await api.searchMeals('not a meal'), isEmpty);
  });
}
