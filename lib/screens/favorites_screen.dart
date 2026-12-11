import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/app_state_view.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    required this.favorites,
    required this.mealApi,
    required this.onToggleFavorite,
    super.key,
  });

  final List<Meal> favorites;
  final MealApi mealApi;
  final Future<void> Function(Meal) onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(22, 22, 22, 6),
            child: Text(
              'Your saved\nrecipes',
              style: TextStyle(
                fontSize: 29,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 5, 22, 18),
            child: Text(
              favorites.isEmpty
                  ? 'Keep the good ones close.'
                  : '${favorites.length} recipes saved for later',
              style: const TextStyle(color: Colors.black54),
            ),
          ),
          Expanded(
            child: favorites.isEmpty
                ? const AppStateView(
                    icon: Icons.favorite_border_rounded,
                    title: 'Nothing saved just yet',
                    message:
                        'Tap the heart on a recipe and it will be waiting here.',
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    itemCount: favorites.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.82,
                    ),
                    itemBuilder: (context, index) {
                      final meal = favorites[index];
                      return MealCard(
                        meal: meal,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => MealDetailScreen(
                              mealId: meal.id,
                              mealApi: mealApi,
                              isFavorite: true,
                              onToggleFavorite: onToggleFavorite,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
