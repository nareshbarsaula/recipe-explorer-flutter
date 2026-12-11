import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/app_network_image.dart';
import '../widgets/app_state_view.dart';

class MealListScreen extends StatefulWidget {
  const MealListScreen({
    required this.category,
    required this.mealApi,
    required this.onMealSelected,
    super.key,
  });

  final String category;
  final MealApi mealApi;
  final ValueChanged<Meal> onMealSelected;

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  List<Meal> _meals = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  Future<void> _loadMeals() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final meals = await widget.mealApi.fetchMealsByCategory(widget.category);
      if (!mounted) return;
      setState(() {
        _meals = meals;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? AppStateView(
                  icon: Icons.wifi_off_rounded,
                  title: 'Could not load these meals',
                  message: _error!,
                  actionLabel: 'Retry',
                  onAction: _loadMeals,
                )
              : _meals.isEmpty
                  ? const AppStateView(
                      icon: Icons.soup_kitchen_outlined,
                      title: 'No meals found',
                      message: 'There are no meals in this category right now.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _meals.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final meal = _meals[index];
                        return Card(
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(8),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(
                                width: 64,
                                height: 64,
                                child: AppNetworkImage(
                                  url: meal.imageUrl,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            title: Text(
                              meal.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => widget.onMealSelected(meal),
                          ),
                        );
                      },
                    ),
    );
  }
}
