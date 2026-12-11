import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../theme.dart';
import '../widgets/app_state_view.dart';
import '../widgets/meal_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    required this.mealApi,
    required this.onMealSelected,
    super.key,
  });

  final MealApi mealApi;
  final ValueChanged<Meal> onMealSelected;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  List<Meal> _meals = [];
  bool _loading = false;
  String? _error;
  String _query = '';
  int _searchVersion = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _query = value.trim();
    _debounce?.cancel();
    _searchVersion++;
    if (_query.isEmpty) {
      setState(() {
        _meals = [];
        _error = null;
        _loading = false;
      });
      return;
    }
    setState(() {
      _meals = [];
      _error = null;
      _loading = true;
    });
    _debounce = Timer(const Duration(milliseconds: 450), _search);
  }

  Future<void> _search() async {
    final query = _query;
    if (query.isEmpty) return;
    final version = ++_searchVersion;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final meals = await widget.mealApi.searchMeals(query);
      if (!mounted || version != _searchVersion) return;
      setState(() {
        _meals = meals;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || version != _searchVersion) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(22, 22, 22, 16),
            child: Text(
              'What sounds\ngood today?',
              style: TextStyle(
                color: inkGreen,
                fontSize: 29,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
            child: TextField(
              controller: _controller,
              onChanged: _onQueryChanged,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) {
                _debounce?.cancel();
                _search();
              },
              decoration: InputDecoration(
                hintText: 'Search for a meal',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _controller.clear();
                          _onQueryChanged('');
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? AppStateView(
                        icon: Icons.wifi_off_rounded,
                        title: 'Search is taking a break',
                        message: _error!,
                        actionLabel: 'Retry',
                        onAction: _search,
                      )
                    : _query.isEmpty
                        ? const AppStateView(
                            icon: Icons.travel_explore_rounded,
                            title: 'Start with a craving',
                            message:
                                'Type a meal name and matching recipes will appear here.',
                          )
                        : _meals.isEmpty
                            ? AppStateView(
                                icon: Icons.search_off_rounded,
                                title: 'No meals found',
                                message: 'Try another name for “$_query”.',
                              )
                            : GridView.builder(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 0, 16, 20),
                                itemCount: _meals.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 12,
                                  childAspectRatio: 0.82,
                                ),
                                itemBuilder: (context, index) {
                                  final meal = _meals[index];
                                  return MealCard(
                                    meal: meal,
                                    onTap: () =>
                                        widget.onMealSelected(meal),
                                  );
                                },
                              ),
          ),
        ],
      ),
    );
  }
}
