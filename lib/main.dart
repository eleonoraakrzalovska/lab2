import 'package:material_ui/material_ui.dart';

import 'screens/categories_screen.dart';
import 'services/meal_api_service.dart';

void main() {
  runApp(RecipesApp(api: MealApiService()));
}

class RecipesApp extends StatelessWidget {
  final MealApiService api;

  const RecipesApp({super.key, required this.api});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
      ),
      home: CategoriesScreen(api: api),
    );
  }
}
