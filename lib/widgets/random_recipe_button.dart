import 'package:material_ui/material_ui.dart';

import '../screens/recipe_screen.dart';
import '../services/meal_api_service.dart';

void _openRandomRecipe(BuildContext context, MealApiService api) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => RecipeScreen.random(api: api)),
  );
}

class RandomRecipeButton extends StatelessWidget {
  final MealApiService api;

  const RandomRecipeButton({super.key, required this.api});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Tooltip(
        message: 'Random recipe of the day',
        child: FilledButton.icon(
          icon: const Icon(Icons.shuffle),
          label: const Text('Random'),
          onPressed: () => _openRandomRecipe(context, api),
        ),
      ),
    );
  }
}

class RandomRecipeBanner extends StatelessWidget {
  final MealApiService api;

  const RandomRecipeBanner({super.key, required this.api});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.primary,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: ListTile(
        textColor: colors.onPrimary,
        iconColor: colors.onPrimary,
        leading: const Icon(Icons.casino, size: 36),
        title: const Text(
          'Random recipe of the day',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: const Text("Can't decide? Tap for a surprise."),
        trailing: const Icon(Icons.arrow_forward),
        onTap: () => _openRandomRecipe(context, api),
      ),
    );
  }
}
