import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';
import '../models/recipe.dart';

class MealApiException implements Exception {
  final String message;

  const MealApiException(this.message);

  @override
  String toString() => message;
}

class MealApiService {
  static const _host = 'www.themealdb.com';
  static const _basePath = '/api/json/v1/1';
  static const _timeout = Duration(seconds: 15);

  final http.Client _client;

  MealApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Category>> getCategories() async => (await _getList(
    'categories.php',
    'categories',
  )).map(Category.fromJson).toList();

  Future<List<Meal>> getMealsByCategory(String category) async =>
      (await _getList('filter.php', 'meals', {
        'c': category,
      })).map(Meal.fromJson).toList();

  Future<List<Meal>> searchMeals(String query) async => (await _getList(
    'search.php',
    'meals',
    {'s': query},
  )).map(Meal.fromJson).toList();

  Future<Recipe> getRecipe(String id) => _getRecipe('lookup.php', {'i': id});

  Future<Recipe> getRandomRecipe() => _getRecipe('random.php');

  Future<Recipe> _getRecipe(String path, [Map<String, String>? query]) async {
    final meals = await _getList(path, 'meals', query);
    if (meals.isEmpty) {
      throw const MealApiException('Recipe not found.');
    }
    return Recipe.fromJson(meals.first);
  }

  Future<List<Map<String, dynamic>>> _getList(
    String path,
    String key, [
    Map<String, String>? query,
  ]) async {
    final response = await _client
        .get(Uri.https(_host, '$_basePath/$path', query))
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw MealApiException('Server error (${response.statusCode}).');
    }
    final body =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final items = body[key];
    return items is List ? items.cast<Map<String, dynamic>>() : [];
  }
}
