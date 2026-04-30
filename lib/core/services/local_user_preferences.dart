import 'dart:collection';

import 'package:shared_preferences/shared_preferences.dart';

class LocalUserPreferences {
  const LocalUserPreferences._();

  static Future<UserLocalState> load(String userId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final Set<String> ingredients =
        prefs.getStringList(_ingredientsKey(userId))?.toSet() ?? <String>{};
    final bool isPremiumUser = prefs.getBool(_premiumKey(userId)) ?? false;
    final bool hasDietarySetup =
        prefs.getBool(_dietarySetupKey(userId)) ?? false;
    final List<String> dietaryHabits =
        prefs.getStringList(_dietaryKey(userId)) ?? <String>[];
    final List<String> allergies =
        prefs.getStringList(_allergiesKey(userId)) ?? <String>[];

    return UserLocalState(
      alwaysAvailableIngredients: ingredients,
      isPremiumUser: isPremiumUser,
      hasDietarySetupCompleted: hasDietarySetup,
      dietaryHabits: dietaryHabits,
      allergies: allergies,
    );
  }

  static Future<void> saveIngredients(
    String userId,
    Set<String> ingredients,
  ) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> sortedIngredients = ingredients.toList()..sort();
    await prefs.setStringList(_ingredientsKey(userId), sortedIngredients);
  }

  static Future<void> savePremiumStatus(
    String userId,
    bool isPremiumUser,
  ) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_premiumKey(userId), isPremiumUser);
  }

  static Future<void> saveDietaryAndAllergies(
    String userId,
    List<String> dietaryHabits,
    List<String> allergies,
  ) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_dietaryKey(userId), dietaryHabits);
    await prefs.setStringList(_allergiesKey(userId), allergies);
    await prefs.setBool(_dietarySetupKey(userId), true);
  }

  static String _ingredientsKey(String userId) =>
      'user.$userId.always_available_ingredients';

  static String _premiumKey(String userId) => 'user.$userId.is_premium';

  static String _dietaryKey(String userId) => 'user.$userId.dietary_habits';
  static String _allergiesKey(String userId) => 'user.$userId.allergies';
  static String _dietarySetupKey(String userId) =>
      'user.$userId.dietary_setup_completed';
}

class UserLocalState {
  UserLocalState({
    required Set<String> alwaysAvailableIngredients,
    required this.isPremiumUser,
    required this.hasDietarySetupCompleted,
    required this.dietaryHabits,
    required this.allergies,
  }) : alwaysAvailableIngredients = UnmodifiableSetView<String>(
         alwaysAvailableIngredients,
       );

  final Set<String> alwaysAvailableIngredients;
  final bool isPremiumUser;
  final bool hasDietarySetupCompleted;
  final List<String> dietaryHabits;
  final List<String> allergies;
}
