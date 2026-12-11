import 'package:material_ui/material_ui.dart';

import 'models/meal.dart';
import 'screens/about_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'screens/meal_detail_screen.dart';
import 'screens/search_screen.dart';
import 'services/favorites_storage.dart';
import 'services/meal_api.dart';
import 'theme.dart';
import 'widgets/app_state_view.dart';

void main() {
  runApp(const SaffronTableApp());
}

class SaffronTableApp extends StatefulWidget {
  const SaffronTableApp({super.key});

  @override
  State<SaffronTableApp> createState() => _SaffronTableAppState();
}

class _SaffronTableAppState extends State<SaffronTableApp> {
  final FavoritesStorage _favoritesStorage = FavoritesStorage();
  final MealApi _mealApi = MealApi();
  Map<String, Meal> _favorites = {};
  bool _loadingFavorites = true;
  String? _favoritesError;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() {
      _loadingFavorites = true;
      _favoritesError = null;
    });

    try {
      final meals = await _favoritesStorage.loadFavorites();
      if (!mounted) return;
      setState(() {
        _favorites = {for (final meal in meals) meal.id: meal};
        _loadingFavorites = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _favoritesError = 'Could not load saved favorites. $error';
        _loadingFavorites = false;
      });
    }
  }

  Future<void> _toggleFavorite(Meal meal) async {
    final updated = Map<String, Meal>.from(_favorites);
    if (updated.containsKey(meal.id)) {
      updated.remove(meal.id);
    } else {
      updated[meal.id] = meal;
    }

    await _favoritesStorage.saveFavorites(updated.values.toList());
    if (!mounted) return;
    setState(() => _favorites = updated);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Saffron Table',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: _loadingFavorites
          ? const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            )
          : _favoritesError != null
              ? Scaffold(
                  body: AppStateView(
                    icon: Icons.bookmark_border_rounded,
                    title: 'Your kitchen is taking a moment',
                    message: _favoritesError!,
                    actionLabel: 'Try again',
                    onAction: _loadFavorites,
                  ),
                )
              : AppShell(
                  mealApi: _mealApi,
                  favorites: _favorites,
                  onToggleFavorite: _toggleFavorite,
                ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({
    required this.mealApi,
    required this.favorites,
    required this.onToggleFavorite,
    super.key,
  });

  final MealApi mealApi;
  final Map<String, Meal> favorites;
  final Future<void> Function(Meal) onToggleFavorite;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void _openAbout() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        mealApi: widget.mealApi,
        onOpenAbout: _openAbout,
        onMealSelected: _openMeal,
      ),
      SearchScreen(
        mealApi: widget.mealApi,
        onMealSelected: _openMeal,
      ),
      FavoritesScreen(
        favorites: widget.favorites.values.toList(),
        mealApi: widget.mealApi,
        onToggleFavorite: widget.onToggleFavorite,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }

  void _openMeal(Meal meal) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MealDetailScreen(
          mealId: meal.id,
          mealApi: widget.mealApi,
          isFavorite: widget.favorites.containsKey(meal.id),
          onToggleFavorite: widget.onToggleFavorite,
        ),
      ),
    );
  }
}
