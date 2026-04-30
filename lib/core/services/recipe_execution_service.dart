import 'package:shared_preferences/shared_preferences.dart';

class RecipeExecutionService {
  static const String _kLastExecutionTime = 'last_recipe_execution_time';
  static const int _cooldownHours = 48;

  final SharedPreferences _prefs;

  RecipeExecutionService(this._prefs);

  static Future<RecipeExecutionService> init() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return RecipeExecutionService(prefs);
  }

  /// Returns null if the user can execute a recipe (either they haven't run one or the 48 hours have passed).
  /// If they are locked out, returns the remaining Duration until they can run again.
  Duration? getRemainingCooldown() {
    final int? lastTimeMillis = _prefs.getInt(_kLastExecutionTime);
    if (lastTimeMillis == null) {
      return null;
    }

    final DateTime lastTime = DateTime.fromMillisecondsSinceEpoch(lastTimeMillis);
    final DateTime now = DateTime.now();
    final Duration difference = now.difference(lastTime);
    final Duration cooldown = const Duration(hours: _cooldownHours);

    if (difference >= cooldown) {
      return null; // Cooldown has passed
    }

    return cooldown - difference;
  }

  Future<void> recordExecution() async {
    await _prefs.setInt(_kLastExecutionTime, DateTime.now().millisecondsSinceEpoch);
  }
}
