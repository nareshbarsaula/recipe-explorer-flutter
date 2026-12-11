import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

class FavoritesStorage {
  static const String _storageKey = 'saved_meals';

  Future<List<Meal>> loadFavorites() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_storageKey);
    if (saved == null || saved.isEmpty) return [];

    final decoded = jsonDecode(saved);
    if (decoded is! List) {
      throw const FormatException('Saved recipes could not be read.');
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Meal.fromJson)
        .where((meal) => meal.id.isNotEmpty)
        .toList();
  }

  Future<void> saveFavorites(List<Meal> meals) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = jsonEncode(meals.map((meal) => meal.toJson()).toList());
    final stored = await preferences.setString(_storageKey, saved);
    if (!stored) {
      throw Exception('Your saved recipes could not be updated.');
    }
  }
}
