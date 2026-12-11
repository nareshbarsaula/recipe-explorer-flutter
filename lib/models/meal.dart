class Ingredient {
  const Ingredient({required this.name, required this.measure});

  final String name;
  final String measure;

  String get label => [measure, name].where((part) => part.isNotEmpty).join(' ');
}

class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.category = '',
    this.area = '',
    this.instructions = '',
    this.youtubeUrl = '',
    this.ingredients = const [],
  });

  final String id;
  final String name;
  final String imageUrl;
  final String category;
  final String area;
  final String instructions;
  final String youtubeUrl;
  final List<Ingredient> ingredients;

  factory Meal.fromJson(Map<String, dynamic> json) {
    final ingredients = <Ingredient>[];
    for (var index = 1; index <= 20; index++) {
      final name = json['strIngredient$index']?.toString().trim() ?? '';
      final measure = json['strMeasure$index']?.toString().trim() ?? '';
      if (name.isNotEmpty) {
        ingredients.add(Ingredient(name: name, measure: measure));
      }
    }

    return Meal(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? 'Untitled meal',
      imageUrl: json['strMealThumb']?.toString() ?? '',
      category: json['strCategory']?.toString() ?? '',
      area: json['strArea']?.toString() ?? '',
      instructions: json['strInstructions']?.toString() ?? '',
      youtubeUrl: json['strYoutube']?.toString() ?? '',
      ingredients: ingredients,
    );
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'idMeal': id,
      'strMeal': name,
      'strMealThumb': imageUrl,
      'strCategory': category,
      'strArea': area,
      'strInstructions': instructions,
      'strYoutube': youtubeUrl,
    };

    for (var index = 0; index < ingredients.length && index < 20; index++) {
      final ingredient = ingredients[index];
      json['strIngredient${index + 1}'] = ingredient.name;
      json['strMeasure${index + 1}'] = ingredient.measure;
    }
    return json;
  }
}
