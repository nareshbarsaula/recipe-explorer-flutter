import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../theme.dart';
import '../widgets/app_network_image.dart';
import '../widgets/app_state_view.dart';

class MealDetailScreen extends StatefulWidget {
  const MealDetailScreen({
    required this.mealId,
    required this.mealApi,
    required this.isFavorite,
    required this.onToggleFavorite,
    super.key,
  });

  final String mealId;
  final MealApi mealApi;
  final bool isFavorite;
  final Future<void> Function(Meal) onToggleFavorite;

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  Meal? _meal;
  bool _loading = true;
  bool _savingFavorite = false;
  bool? _isFavorite;
  String? _error;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
    _loadMeal();
  }

  Future<void> _loadMeal() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final meal = await widget.mealApi.fetchMealDetails(widget.mealId);
      if (!mounted) return;
      setState(() {
        _meal = meal;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    final meal = _meal;
    if (meal == null || _savingFavorite) return;
    setState(() => _savingFavorite = true);
    try {
      await widget.onToggleFavorite(meal);
      if (!mounted) return;
      setState(() {
        _isFavorite = !(_isFavorite ?? false);
        _savingFavorite = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isFavorite!
                ? 'Saved to your recipes'
                : 'Removed from saved recipes',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _savingFavorite = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update favorites. $error'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _copyIngredients(Meal meal) async {
    final text =
        meal.ingredients.map((ingredient) => ingredient.label).join('\n');
    try {
      await Clipboard.setData(ClipboardData(text: text));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingredients copied to clipboard')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not copy ingredients. $error'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? AppStateView(
                  icon: Icons.wifi_off_rounded,
                  title: 'Could not open this recipe',
                  message: _error!,
                  actionLabel: 'Retry',
                  onAction: _loadMeal,
                )
              : _buildRecipe(context, _meal!),
    );
  }

  Widget _buildRecipe(BuildContext context, Meal meal) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 310,
          backgroundColor: warmCream,
          leading: Padding(
            padding: const EdgeInsets.all(7),
            child: CircleAvatar(
              backgroundColor: Colors.white.withValues(alpha: 0.92),
              child: IconButton(
                tooltip: 'Go back',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_rounded, color: inkGreen),
              ),
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.all(7),
              child: CircleAvatar(
                backgroundColor: Colors.white.withValues(alpha: 0.92),
                child: IconButton(
                  tooltip: _isFavorite == true
                      ? 'Remove from saved recipes'
                      : 'Save recipe',
                  onPressed: _savingFavorite ? null : _toggleFavorite,
                  icon: _savingFavorite
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          _isFavorite == true
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: _isFavorite == true ? Colors.red : inkGreen,
                        ),
                ),
              ),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: AppNetworkImage(url: meal.imageUrl, fit: BoxFit.cover),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: inkGreen,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (meal.category.isNotEmpty)
                      _InfoChip(icon: Icons.local_dining, label: meal.category),
                    if (meal.area.isNotEmpty)
                      _InfoChip(icon: Icons.public, label: meal.area),
                  ],
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _sectionTitle(context, 'Ingredients'),
                    if (meal.ingredients.isNotEmpty)
                      TextButton.icon(
                        onPressed: () => _copyIngredients(meal),
                        icon: const Icon(Icons.copy_rounded),
                        label: const Text('Copy ingredients'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (meal.ingredients.isEmpty)
                  const Text('Ingredient details are not available.')
                else
                  ...meal.ingredients.map(
                    (ingredient) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 5),
                            child: Icon(
                              Icons.circle,
                              size: 7,
                              color: saffron,
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Text(
                              ingredient.label,
                              style: const TextStyle(height: 1.35),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 22),
                _sectionTitle(context, 'How to make it'),
                const SizedBox(height: 12),
                Text(
                  meal.instructions.isEmpty
                      ? 'Cooking instructions are not available.'
                      : meal.instructions,
                  style: const TextStyle(height: 1.65, fontSize: 15),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: inkGreen,
            fontWeight: FontWeight.w800,
          ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16, color: inkGreen),
      label: Text(label),
      backgroundColor: const Color(0xFFE9EFE8),
      side: BorderSide.none,
    );
  }
}
