import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../services/meal_api_service.dart';
import '../widgets/category_card.dart';
import '../widgets/message_view.dart';
import '../widgets/random_recipe_button.dart';
import '../widgets/search_field.dart';
import 'meals_screen.dart';

class CategoriesScreen extends StatefulWidget {
  final MealApiService api;

  const CategoriesScreen({super.key, required this.api});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late Future<List<Category>> _categories = widget.api.getCategories();
  String _query = '';

  void _retry() {
    setState(() {
      _categories = widget.api.getCategories();
    });
  }

  void _openCategory(Category category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MealsScreen(api: widget.api, category: category.name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipes'),
        actions: [RandomRecipeButton(api: widget.api)],
      ),
      body: Column(
        children: [
          SearchField(
            hint: 'Search categories',
            onChanged: (value) =>
                setState(() => _query = value.trim().toLowerCase()),
          ),
          RandomRecipeBanner(api: widget.api),
          Expanded(
            child: FutureBuilder<List<Category>>(
              future: _categories,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return MessageView.error(onRetry: _retry);
                }
                final visible = snapshot.data!
                    .where((c) => c.name.toLowerCase().contains(_query))
                    .toList();
                if (visible.isEmpty) {
                  return const MessageView(
                    icon: Icons.search_off,
                    message: 'No categories found.',
                  );
                }
                return ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, index) => CategoryCard(
                    category: visible[index],
                    onTap: () => _openCategory(visible[index]),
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
