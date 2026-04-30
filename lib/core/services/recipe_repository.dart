import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/recipe.dart';

/// Repository that loads recipes from a single unified JSON asset file.
class RecipeRepository {
  RecipeRepository._();

  static final RecipeRepository _instance = RecipeRepository._();
  static RecipeRepository get instance => _instance;

  List<Recipe>? _allRecipesCache;

  static const String _recipesFile = 'assets/recipes/recipes.json';

  Future<List<Recipe>> loadAllRecipes() async {
    if (_allRecipesCache != null) {
      return _allRecipesCache!;
    }
    try {
      final String jsonString = await rootBundle.loadString(_recipesFile);
      final Map<String, dynamic> data =
          json.decode(jsonString) as Map<String, dynamic>;
      final List<dynamic> rawRecipes = data['recipes'] as List<dynamic>;
      final List<Recipe> recipes = rawRecipes
          .map((dynamic r) => Recipe.fromJson(r as Map<String, dynamic>))
          .toList();
      _allRecipesCache = recipes;
      return recipes;
    } catch (e) {
      return const <Recipe>[];
    }
  }

  void clearCache() {
    _allRecipesCache = null;
  }
}
