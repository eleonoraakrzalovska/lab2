import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api_service.dart';
import '../widgets/meal_card.dart';
import '../widgets/message_view.dart';
import '../widgets/random_recipe_button.dart';
import '../widgets/search_field.dart';
import 'recipe_screen.dart';

class MealsScreen extends StatefulWidget {
  final MealApiService api;
  final String category;

  const MealsScreen({super.key, required this.api, required this.category});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  late Future<List<Meal>> _visible = _loadCategory();
  List<Meal>? _categoryMeals;
  String _query = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<List<Meal>> _loadCategory() async =>
      _categoryMeals ??= await widget.api.getMealsByCategory(widget.category);

  Future<List<Meal>> _search(String query) async {
    final (categoryMeals, found) = await (
      _loadCategory(),
      widget.api.searchMeals(query),
    ).wait;
    final lowerQuery = query.toLowerCase();
    final byId = <String, Meal>{
      for (final meal in categoryMeals)
        if (meal.name.toLowerCase().contains(lowerQuery)) meal.id: meal,
      for (final meal in found)
        if (meal.category == widget.category) meal.id: meal,
    };
    return byId.values.toList();
  }

  void _load() {
    setState(() {
      _visible = _query.isEmpty ? _loadCategory() : _search(_query);
    });
  }

  void _onQueryChanged(String value) {
    _query = value.trim();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _load);
  }

  void _openRecipe(Meal meal) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RecipeScreen(api: widget.api, mealId: meal.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
        actions: [RandomRecipeButton(api: widget.api)],
      ),
      body: Column(
        children: [
          SearchField(hint: 'Search meals', onChanged: _onQueryChanged),
          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: _visible,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return MessageView.error(onRetry: _load);
                }
                final meals = snapshot.data!;
                if (meals.isEmpty) {
                  return const MessageView(
                    icon: Icons.search_off,
                    message: 'No meals found.',
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 240,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: meals.length,
                  itemBuilder: (context, index) => MealCard(
                    meal: meals[index],
                    onTap: () => _openRecipe(meals[index]),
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
