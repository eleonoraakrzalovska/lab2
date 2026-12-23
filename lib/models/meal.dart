class Meal {
  final String id;
  final String name;
  final String imageUrl;

  final String? category;

  const Meal({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.category,
  });

  factory Meal.fromJson(Map<String, dynamic> json) => Meal(
    id: json['idMeal'] as String,
    name: json['strMeal'] as String,
    imageUrl: json['strMealThumb'] as String? ?? '',
    category: json['strCategory'] as String?,
  );
}
