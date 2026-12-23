class Ingredient {
  final String name;
  final String measure;

  const Ingredient({required this.name, required this.measure});
}

class Recipe {
  final String id;
  final String name;
  final String imageUrl;
  final String category;
  final String area;
  final String instructions;
  final List<Ingredient> ingredients;
  final String? youtubeUrl;

  const Recipe({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.category,
    required this.area,
    required this.instructions,
    required this.ingredients,
    this.youtubeUrl,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    String text(String key) => (json[key] as String? ?? '').trim();

    final ingredients = <Ingredient>[
      for (var i = 1; i <= 20; i++)
        if (text('strIngredient$i').isNotEmpty)
          Ingredient(
            name: text('strIngredient$i'),
            measure: text('strMeasure$i'),
          ),
    ];
    final youtube = text('strYoutube');

    return Recipe(
      id: text('idMeal'),
      name: text('strMeal'),
      imageUrl: text('strMealThumb'),
      category: text('strCategory'),
      area: text('strArea'),
      instructions: text('strInstructions'),
      ingredients: ingredients,
      youtubeUrl: youtube.isEmpty ? null : youtube,
    );
  }
}
