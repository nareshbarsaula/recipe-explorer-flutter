import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

class MealApi {
  MealApi({http.Client? client}) : _client = client ?? http.Client();

  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  final http.Client _client;

  Future<List<Category>> fetchCategories() async {
    final data = await _getJson('/categories.php');
    final categories = data['categories'];
    if (categories == null) return [];
    if (categories is! List) {
      throw const FormatException('The category list could not be read.');
    }
    return categories
        .whereType<Map<String, dynamic>>()
        .map(Category.fromJson)
        .toList();
  }

  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final data = await _getJson(
      '/filter.php',
      query: {'c': category},
    );
    return _parseMeals(data['meals']);
  }

  Future<List<Meal>> searchMeals(String query) async {
    final data = await _getJson('/search.php', query: {'s': query});
    return _parseMeals(data['meals']);
  }

  Future<Meal> fetchMealDetails(String id) async {
    final data = await _getJson('/lookup.php', query: {'i': id});
    final meals = _parseMeals(data['meals']);
    if (meals.isEmpty) {
      throw Exception('This recipe could not be found.');
    }
    return meals.first;
  }

  Future<Map<String, dynamic>> _getJson(
    String path, {
    Map<String, String>? query,
  }) async {
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: query);
    late final http.Response response;
    try {
      response = await _client.get(uri);
    } on http.ClientException {
      throw Exception('Could not connect. Check your internet and try again.');
    }

    if (response.statusCode != 200) {
      throw Exception('The recipe service is unavailable. Please try again.');
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException();
      }
      return decoded;
    } on FormatException {
      throw Exception('The recipe service returned unreadable data.');
    }
  }

  List<Meal> _parseMeals(dynamic value) {
    if (value == null) return [];
    if (value is! List) {
      throw const FormatException('The recipe list could not be read.');
    }
    return value
        .whereType<Map<String, dynamic>>()
        .map(Meal.fromJson)
        .where((meal) => meal.id.isNotEmpty)
        .toList();
  }
}
