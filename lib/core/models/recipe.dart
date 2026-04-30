class IngredientMeasure {
  const IngredientMeasure(this.amount, this.unit);

  final double amount;
  final String unit;

  String scaledText(double factor) {
    final double scaled = amount * factor;
    final bool isWhole = scaled == scaled.roundToDouble();
    final String amountText = isWhole
        ? scaled.toStringAsFixed(0)
        : scaled.toStringAsFixed(1);
    return '$amountText $unit';
  }

  factory IngredientMeasure.fromJson(Map<String, dynamic> json) {
    return IngredientMeasure(
      (json['amount'] as num).toDouble(),
      json['unit'] as String,
    );
  }
}

class RecipeStep {
  const RecipeStep({
    required this.description,
    this.durationInSeconds,
    this.actionType = 'general',
  });

  final String description;
  final int? durationInSeconds;
  final String actionType; // e.g. 'chop', 'mix', 'boil', 'bake', 'fry', 'rest', 'general'

  factory RecipeStep.fromJson(Map<String, dynamic> json) {
    return RecipeStep(
      description: json['description'] as String,
      durationInSeconds: json['durationInSeconds'] as int?,
      actionType: json['actionType'] as String? ?? 'general',
    );
  }
}

class Recipe {
  const Recipe({
    this.id = '',
    required this.name,
    required this.baseServings,
    required this.ingredients,
    required this.steps,
    required this.rating,
    this.type = 'Tuzlu',
    this.mealType = 'Öğle/Akşam Yemeği',
    this.category = '',
    this.difficulty = 'Orta',
    this.imageUrl,
    this.prepTimeMinutes = 15,
    this.tips = const <String>[],
    this.healthLabels = const <String>[],
  });

  final String id;
  final String name;
  final int baseServings;
  final Map<String, IngredientMeasure> ingredients;
  final List<RecipeStep> steps;
  final double rating;
  final String type; // Ana Yemek, Tatlı, Tuzlu, Çorba, İçecek
  final String mealType; // Kahvaltılık, Öğle Yemeği, Akşam Yemeği, Ara Öğün
  final String category; // Alt kategori
  final String difficulty; // Kolay, Orta, Zor
  final String? imageUrl;
  final int prepTimeMinutes;
  final List<String> tips;
  final List<String> healthLabels;

  Set<String> get requiredIngredients => ingredients.keys.toSet();

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> rawIngredients =
        json['ingredients'] as Map<String, dynamic>;
    final Map<String, IngredientMeasure> ingredients =
        rawIngredients.map((String key, dynamic value) {
      return MapEntry(key, IngredientMeasure.fromJson(value as Map<String, dynamic>));
    });

    final List<dynamic> rawSteps = json['steps'] as List<dynamic>;
    final List<RecipeStep> steps = rawSteps
        .map((dynamic s) => RecipeStep.fromJson(s as Map<String, dynamic>))
        .toList();

    return Recipe(
      id: json['id'] as String? ?? '',
      name: json['name'] as String,
      baseServings: json['baseServings'] as int? ?? 2,
      ingredients: ingredients,
      steps: steps,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      type: json['type'] as String? ?? 'Tuzlu',
      mealType: json['mealType'] as String? ?? 'Öğle/Akşam Yemeği',
      category: json['category'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? 'Orta',
      imageUrl: json['imageUrl'] as String?,
      prepTimeMinutes: json['prepTimeMinutes'] as int? ?? 15,
      tips: (json['tips'] as List<dynamic>?)?.map((dynamic t) => t as String).toList() ?? const <String>[],
      healthLabels: (json['healthLabels'] as List<dynamic>?)?.map((dynamic l) => l as String).toList() ?? const <String>[],
    );
  }
}
