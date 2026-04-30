import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/services/auth_service.dart';
import 'core/services/local_user_preferences.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_screen.dart';
import 'features/auth/update_password_screen.dart';
import 'features/navigation/main_shell.dart';
import 'features/pantry/dietary_setup_screen.dart';
import 'features/pantry/pantry_setup_screen.dart';
import 'features/splash/splash_screen.dart';

class TarifAvcisiAppRoot extends StatefulWidget {
  const TarifAvcisiAppRoot({super.key});

  @override
  State<TarifAvcisiAppRoot> createState() => _TarifAvcisiAppRootState();
}

class _TarifAvcisiAppRootState extends State<TarifAvcisiAppRoot> {
  StreamSubscription<AuthState>? _authSubscription;
  final Set<String> _alwaysAvailableIngredients = <String>{};
  List<String> _dietaryHabits = <String>[];
  List<String> _allergies = <String>[];
  bool _hasDietarySetupCompleted = false;

  bool _hasCompletedSplash = false;
  bool _hasResolvedAuthState = false;
  bool _isAuthenticated = false;
  bool _isPasswordRecovery = false;
  bool _isLoadingUserState = false;
  bool _isPremiumUser = false;
  String? _activeUserId;

  @override
  void initState() {
    super.initState();
    _seedInitialAuthState();
    _authSubscription = AuthService.instance.authStateChanges.listen(
      _onAuthStateChanged,
    );
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  void _onSplashFinished() {
    setState(() {
      _hasCompletedSplash = true;
    });
  }

  void _seedInitialAuthState() {
    final User? currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser == null) {
      _hasResolvedAuthState = true;
      _isAuthenticated = false;
      _isLoadingUserState = false;
      return;
    }

    _activeUserId = currentUser.id;
    _hasResolvedAuthState = true;
    _isAuthenticated = true;
    _isLoadingUserState = true;
    unawaited(_restoreUserState(currentUser.id));
  }

  void _onAuthStateChanged(AuthState authState) {
    if (authState.event == AuthChangeEvent.passwordRecovery) {
      setState(() {
        _isPasswordRecovery = true;
        _hasResolvedAuthState = true;
      });
      return;
    }

    final User? user = authState.session?.user;
    if (user == null) {
      setState(() {
        _activeUserId = null;
        _hasResolvedAuthState = true;
        _isAuthenticated = false;
        _isPasswordRecovery = false;
        _isLoadingUserState = false;
        _alwaysAvailableIngredients.clear();
        _dietaryHabits = <String>[];
        _allergies = <String>[];
        _hasDietarySetupCompleted = false;
        _isPremiumUser = false;
      });
      return;
    }

    if (_activeUserId == user.id && _hasResolvedAuthState) {
      setState(() {
        _isAuthenticated = true;
        _isLoadingUserState = false;
      });
      return;
    }

    setState(() {
      _activeUserId = user.id;
      _hasResolvedAuthState = true;
      _isAuthenticated = true;
      _isLoadingUserState = true;
    });

    unawaited(_restoreUserState(user.id));
  }

  Future<void> _restoreUserState(String userId) async {
    final UserLocalState localState = await LocalUserPreferences.load(userId);
    if (!mounted || _activeUserId != userId) {
      return;
    }

    setState(() {
      _alwaysAvailableIngredients
        ..clear()
        ..addAll(localState.alwaysAvailableIngredients);
      _isPremiumUser = localState.isPremiumUser;
      _hasDietarySetupCompleted = localState.hasDietarySetupCompleted;
      _dietaryHabits = localState.dietaryHabits;
      _allergies = localState.allergies;
      _isLoadingUserState = false;
    });
  }

  Future<void> _onPantryCompleted(Set<String> ingredients) async {
    setState(() {
      _alwaysAvailableIngredients
        ..clear()
        ..addAll(ingredients);
    });

    final String? userId = _activeUserId;
    if (userId != null) {
      await LocalUserPreferences.saveIngredients(userId, ingredients);
    }
  }

  Future<void> _onDietaryCompleted(List<String> habits, List<String> allergies) async {
    setState(() {
      _dietaryHabits = habits;
      _allergies = allergies;
      _hasDietarySetupCompleted = true;
    });

    final String? userId = _activeUserId;
    if (userId != null) {
      await LocalUserPreferences.saveDietaryAndAllergies(userId, habits, allergies);
    }
  }

  void _onLogout() {
    unawaited(AuthService.instance.signOut());
  }

  void _onPremiumStatusChanged(bool isPremiumUser) {
    setState(() {
      _isPremiumUser = isPremiumUser;
    });

    final String? userId = _activeUserId;
    if (userId != null) {
      unawaited(LocalUserPreferences.savePremiumStatus(userId, isPremiumUser));
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget currentScreen;

    if (!_hasCompletedSplash) {
      currentScreen = SplashScreen(onFinished: _onSplashFinished);
    } else if (_isPasswordRecovery) {
      currentScreen = UpdatePasswordScreen(
        onCompleted: () => setState(() {
          _isPasswordRecovery = false;
        }),
      );
    } else if (!_hasResolvedAuthState || _isLoadingUserState) {
      currentScreen = const _AppLoadingScreen();
    } else if (!_isAuthenticated) {
      currentScreen = const AuthScreen();
    } else if (_alwaysAvailableIngredients.isEmpty) {
      currentScreen = PantrySetupScreen(onCompleted: _onPantryCompleted);
    } else if (!_hasDietarySetupCompleted) {
      currentScreen = DietarySetupScreen(onCompleted: _onDietaryCompleted);
    } else {
      currentScreen = MainShell(
        alwaysAvailableIngredients: _alwaysAvailableIngredients,
        dietaryHabits: _dietaryHabits,
        allergies: _allergies,
        isPremiumUser: _isPremiumUser,
        onPremiumStatusChanged: _onPremiumStatusChanged,
        onLogout: _onLogout,
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tarif Avcısı',
      theme: buildTarifTheme(),
      home: AnimatedSwitcher(
        duration: AppDurations.medium,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: KeyedSubtree(
          key: ValueKey<String>(currentScreen.runtimeType.toString()),
          child: currentScreen,
        ),
      ),
    );
  }
}

class _AppLoadingScreen extends StatelessWidget {
  const _AppLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            CircularProgressIndicator(),
            SizedBox(height: AppSpacing.x2),
            Text('Oturum hazırlanıyor...'),
          ],
        ),
      ),
    );
  }
}
