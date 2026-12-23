import 'package:material_ui/material_ui.dart';

import '../screens/recipe_screen.dart';
import '../services/meal_api_service.dart';

class RandomRecipeButton extends StatelessWidget {
  final MealApiService api;

  const RandomRecipeButton({super.key, required this.api});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Random recipe of the day',
      icon: const Icon(Icons.shuffle),
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => RecipeScreen.random(api: api)),
      ),
    );
  }
}
