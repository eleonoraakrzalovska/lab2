import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';
import '../services/meal_api_service.dart';
import '../widgets/message_view.dart';
import '../widgets/recipe_details.dart';

class RecipeScreen extends StatefulWidget {
  final MealApiService api;

  final String? mealId;

  const RecipeScreen({
    super.key,
    required this.api,
    required String this.mealId,
  });

  const RecipeScreen.random({super.key, required this.api}) : mealId = null;

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  late Future<Recipe> _recipe = _fetch();

  Future<Recipe> _fetch() {
    final id = widget.mealId;
    return id == null ? widget.api.getRandomRecipe() : widget.api.getRecipe(id);
  }

  void _reload() {
    setState(() {
      _recipe = _fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isRandom = widget.mealId == null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isRandom ? 'Random recipe of the day' : 'Recipe'),
        actions: [
          if (isRandom)
            IconButton(
              tooltip: 'Another recipe',
              icon: const Icon(Icons.refresh),
              onPressed: _reload,
            ),
        ],
      ),
      body: FutureBuilder<Recipe>(
        future: _recipe,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return MessageView.error(onRetry: _reload);
          }
          return RecipeDetails(recipe: snapshot.data!);
        },
      ),
    );
  }
}
