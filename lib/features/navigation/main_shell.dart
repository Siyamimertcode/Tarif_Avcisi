import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/services/recipe_repository.dart';
import '../../core/models/recipe.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/text_utils.dart';
import '../../core/widgets/app_logo.dart';
import 'recipe_detail_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.alwaysAvailableIngredients,
    required this.dietaryHabits,
    required this.allergies,
    required this.isPremiumUser,
    required this.onPremiumStatusChanged,
    required this.onLogout,
  });

  final Set<String> alwaysAvailableIngredients;
  final List<String> dietaryHabits;
  final List<String> allergies;
  final bool isPremiumUser;
  final ValueChanged<bool> onPremiumStatusChanged;
  final VoidCallback onLogout;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  final Set<String> _favoriteRecipes = <String>{};
  List<Recipe> _recipes = <Recipe>[];
  bool _recipesLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    final List<Recipe> recipes = await RecipeRepository.instance
        .loadAllRecipes();
    if (mounted) {
      setState(() {
        _recipes = recipes;
        _recipesLoaded = true;
      });
    }
  }

  void _openTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  static const int _maxFreeFavorites = 5;

  void _toggleFavorite(String recipeName) {
    setState(() {
      if (_favoriteRecipes.contains(recipeName)) {
        _favoriteRecipes.remove(recipeName);
      } else {
        // Free user limit check
        if (!widget.isPremiumUser &&
            _favoriteRecipes.length >= _maxFreeFavorites) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Ücretsiz planda en fazla 5 tarif favorileyebilirsin.\nSınırsız favori için Premium\'a geç!',
              ),
              action: SnackBarAction(label: 'Premium', onPressed: _openPremium),
            ),
          );
          return;
        }
        _favoriteRecipes.add(recipeName);
      }
    });
  }

  Future<void> _openSettings() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SettingsPage()));
  }

  Future<void> _openHelpCenter() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const HelpCenterPage()));
  }

  Future<void> _openPremium() async {
    final bool? didPurchase = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => PremiumPage(isPremiumUser: widget.isPremiumUser),
      ),
    );

    if ((didPurchase ?? false) && !widget.isPremiumUser) {
      widget.onPremiumStatusChanged(true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Premium hesabın aktif edildi.')),
        );
      }
    }
  }

  Future<void> _openNotificationPreferences() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const NotificationSettingsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    const List<String> titles = <String>[
      'Ana Sayfa',
      'Keşfet',
      'Favori Tarifler',
      'Profil',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_currentIndex]),
        actions: widget.isPremiumUser
            ? const <Widget>[_AppBarPremiumAction(), SizedBox(width: 12)]
            : const <Widget>[SizedBox(width: 12)],
      ),
      drawer: AppDrawer(
        currentIndex: _currentIndex,
        isPremiumUser: widget.isPremiumUser,
        onSelectTab: (int index) {
          Navigator.of(context).pop();
          _openTab(index);
        },
        onOpenSettings: () {
          Navigator.of(context).pop();
          _openSettings();
        },
        onOpenNotifications: () {
          Navigator.of(context).pop();
          _openNotificationPreferences();
        },
        onOpenHelpCenter: () {
          Navigator.of(context).pop();
          _openHelpCenter();
        },
        onOpenPremium: () {
          Navigator.of(context).pop();
          _openPremium();
        },
        onLogout: () {
          Navigator.of(context).pop(); // drawer’ı kapat
          showDialog<void>(
            context: context,
            builder: (BuildContext ctx) => AlertDialog(
              actionsAlignment: MainAxisAlignment.center,
              title: const Text('Çıkış Yap'),
              content: const Text('Çıkış yapmak istediğinize emin misiniz?'),
              actions: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('İptal'),
                    ),
                    const SizedBox(width: 16),
                    FilledButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        widget.onLogout();
                      },
                      child: const Text('Evet'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
      body: AnimatedSwitcher(
        duration: AppDurations.medium,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (Widget child, Animation<double> animation) {
          final Animation<Offset> offset = Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: offset, child: child),
          );
        },
        child: KeyedSubtree(
          key: ValueKey<int>(_currentIndex),
          child: switch (_currentIndex) {
            0 => HomePage(
              alwaysIngredients: widget.alwaysAvailableIngredients,
              recipes: _recipes,
              onGoExplore: () => _openTab(1),
              isPremiumUser: widget.isPremiumUser,
            ),
            1 => DiscoverPage(
              recipes: _recipes,
              alwaysIngredients: widget.alwaysAvailableIngredients,
              favorites: _favoriteRecipes,
              onToggleFavorite: _toggleFavorite,
              isPremiumUser: widget.isPremiumUser,
              onOpenPremium: _openPremium,
            ),
            2 => FavoriteRecipesPage(
              recipes: _recipes,
              favorites: _favoriteRecipes,
              onToggleFavorite: _toggleFavorite,
              isPremiumUser: widget.isPremiumUser,
              onOpenPremium: _openPremium,
            ),
            _ => ProfilePage(
              alwaysIngredients: widget.alwaysAvailableIngredients,
              dietaryHabits: widget.dietaryHabits,
              allergies: widget.allergies,
              onLogout: widget.onLogout,
              isPremiumUser: widget.isPremiumUser,
              onOpenSettings: _openSettings,
            ),
          },
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.borderLight)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _openTab,
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Ana Sayfa',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.explore_rounded),
              label: 'Keşfet',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_rounded),
              label: 'Favori Tarifler',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}

class _AppBarPremiumAction extends StatelessWidget {
  const _AppBarPremiumAction();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.premiumGoldSoft,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: AppColors.premiumGold.withValues(alpha: 0.55),
          ),
        ),
        child: const Row(
          children: <Widget>[
            Icon(
              Icons.workspace_premium_rounded,
              size: 16,
              color: AppColors.premiumGold,
            ),
            SizedBox(width: 4),
            Text(
              'Premium',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.currentIndex,
    required this.isPremiumUser,
    required this.onSelectTab,
    required this.onOpenSettings,
    required this.onOpenNotifications,
    required this.onOpenHelpCenter,
    required this.onOpenPremium,
    required this.onLogout,
  });

  final int currentIndex;
  final bool isPremiumUser;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenHelpCenter;
  final VoidCallback onOpenPremium;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: AppColors.greenPrimary,
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[
                      AppColors.greenPrimary,
                      AppColors.greenSecondary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: <Widget>[
                    const AppLogo(size: 130, showPremiumRing: true),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  color: AppColors.white,
                  child: Column(
                    children: <Widget>[
                      const _DrawerSectionTitle(title: 'Menü'),
                      _DrawerItem(
                        icon: Icons.home_rounded,
                        text: 'Ana Sayfa',
                        selected: currentIndex == 0,
                        onTap: () => onSelectTab(0),
                      ),
                      _DrawerItem(
                        icon: Icons.explore_rounded,
                        text: 'Keşfet',
                        selected: currentIndex == 1,
                        onTap: () => onSelectTab(1),
                      ),
                      _DrawerItem(
                        icon: Icons.favorite_rounded,
                        text: 'Favori Tarifler',
                        selected: currentIndex == 2,
                        onTap: () => onSelectTab(2),
                      ),
                      _DrawerItem(
                        icon: Icons.person_rounded,
                        text: 'Profil',
                        selected: currentIndex == 3,
                        onTap: () => onSelectTab(3),
                      ),
                      const SizedBox(height: 2),
                      const _DrawerSectionTitle(title: 'Ayarlar ve Destek'),
                      _DrawerItem(
                        icon: Icons.settings_rounded,
                        text: 'Ayarlar',
                        selected: false,
                        onTap: onOpenSettings,
                      ),
                      _DrawerItem(
                        icon: Icons.notifications_active_rounded,
                        text: 'Bildirim Tercihleri',
                        selected: false,
                        onTap: onOpenNotifications,
                      ),
                      _DrawerItem(
                        icon: Icons.help_center_rounded,
                        text: 'Yardım Merkezi',
                        selected: false,
                        onTap: onOpenHelpCenter,
                      ),
                      _DrawerItem(
                        icon: Icons.workspace_premium_rounded,
                        text: isPremiumUser ? 'Premium' : 'Üyeliği Yükselt',
                        selected: false,
                        iconColor: isPremiumUser
                            ? AppColors.premiumGold
                            : AppColors.greenPrimary,
                        onTap: onOpenPremium,
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                        child: OutlinedButton.icon(
                          onPressed: onLogout,
                          icon: const Icon(Icons.logout_rounded),
                          label: const Text('Çıkış Yap'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerSectionTitle extends StatelessWidget {
  const _DrawerSectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.textHint,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.text,
    required this.selected,
    required this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final String text;
  final bool selected;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 2, 10, 0),
      child: ListTile(
        dense: true,
        visualDensity: const VisualDensity(vertical: -1),
        minTileHeight: 42,
        selected: selected,
        selectedTileColor: AppColors.greenSurface,
        hoverColor: AppColors.greenSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(icon, color: iconColor ?? AppColors.greenPrimary),
        title: Text(text, style: Theme.of(context).textTheme.bodyLarge),
        onTap: onTap,
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.alwaysIngredients,
    required this.recipes,
    required this.onGoExplore,
    required this.isPremiumUser,
  });

  final Set<String> alwaysIngredients;
  final List<Recipe> recipes;
  final VoidCallback onGoExplore;
  final bool isPremiumUser;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Pick today's recipe deterministically by day-of-year index
  Recipe _getDailyRecipe(List<Recipe> recipes) {
    if (recipes.isEmpty) {
      return Recipe(
        name: 'Yükleniyor...',
        baseServings: 1,
        ingredients: <String, IngredientMeasure>{},
        steps: <RecipeStep>[],
        rating: 0,
      );
    }
    final DateTime now = DateTime.now();
    final int dayOfYear = now.difference(DateTime(now.year)).inDays;
    return recipes[dayOfYear % recipes.length];
  }

  @override
  Widget build(BuildContext context) {
    final Recipe daily = _getDailyRecipe(widget.recipes);
    final List<String> pantry = widget.alwaysIngredients.toList()..sort();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.x2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // ── Hero banner ──────────────────────────────────────
          TweenAnimationBuilder<double>(
            duration: AppDurations.medium,
            tween: Tween<double>(begin: 0.05, end: 0),
            curve: Curves.easeOutCubic,
            builder: (BuildContext context, double value, Widget? child) {
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateX(value)
                  ..rotateY(-value * 0.5),
                child: child,
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.x3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: <Color>[
                    AppColors.greenPrimary,
                    AppColors.greenSecondary,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.greenPrimary.withValues(alpha: 0.26),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SizedBox(height: AppSpacing.x2),
                  Text(
                    'Bugün mutfakta ne yapmak istersin?',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppColors.white,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x1),
                  Text(
                    'Yemeği seç, porsiyonu güncelle ve eldeki malzemelere göre en doğru tarifi yakala.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.white.withValues(alpha: 0.92),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  SizedBox(
                    width: 220,
                    child: FilledButton.icon(
                      onPressed: widget.onGoExplore,
                      icon: const Icon(Icons.explore_rounded),
                      label: const Text('Keşfe Başla'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          // ── KPI row ────────────────────────────────────────────
          Row(
            children: <Widget>[
              Expanded(
                child: _KpiCard(
                  title: 'Tarif Sayısı',
                  value: '+1000',
                  icon: Icons.menu_book_rounded,
                  color: AppColors.greenPrimary,
                ),
              ),
              const SizedBox(width: AppSpacing.x1),
              Expanded(
                child: _KpiCard(
                  title: 'Sabit Malzeme',
                  value: '${pantry.length}',
                  icon: Icons.inventory_2_rounded,
                  color: AppColors.orangeSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.x2),
          // ── Feature cards ──────────────────────────────────────
          _FeatureCard(
            badge: '1. Özellik',
            title: 'Yemeği seç, tarifi porsiyona göre al',
            description:
                'Kişi sayısını değiştirdiğinde malzeme miktarları otomatik güncellenir.',
            icon: Icons.menu_book_rounded,
            buttonText: 'Yemekten Tarif Akışını Aç',
            onPressed: widget.onGoExplore,
            useSecondaryButton: false,
          ),
          const SizedBox(height: AppSpacing.x2),
          _FeatureCard(
            badge: '2. Özellik',
            title: 'Malzemene göre tarif oluştur',
            description:
                'Seçili malzemelerle yapabileceklerini ve tek eksik malzeme önerilerini gör.',
            icon: Icons.kitchen_rounded,
            buttonText: 'Malzemeden Tarif Akışını Aç',
            onPressed: widget.onGoExplore,
            useSecondaryButton: true,
          ),
          const SizedBox(height: AppSpacing.x2),
          if (widget.isPremiumUser) ...<Widget>[
            const _PremiumBanner(),
            const SizedBox(height: AppSpacing.x2),
          ],
          // ── Günün Yemeği (en altta) ───────────────────────────
          _DailyRecipeCard(recipe: daily),
          const SizedBox(height: AppSpacing.x2),
        ],
      ),
    );
  }
}

// ── Günün Yemeği Kartı ────────────────────────────────────────────────────
class _DailyRecipeCard extends StatefulWidget {
  const _DailyRecipeCard({required this.recipe});
  final Recipe recipe;

  @override
  State<_DailyRecipeCard> createState() => _DailyRecipeCardState();
}

class _DailyRecipeCardState extends State<_DailyRecipeCard> {
  late Duration _remaining;
  late final Stream<Duration> _ticker;

  Duration _calcRemaining() {
    final DateTime now = DateTime.now();
    final DateTime midnight = DateTime(now.year, now.month, now.day + 1);
    return midnight.difference(now);
  }

  @override
  void initState() {
    super.initState();
    _remaining = _calcRemaining();
    // Tick every second
    _ticker = Stream<Duration>.periodic(
      const Duration(seconds: 1),
      (_) => _calcRemaining(),
    );
  }

  String _fmt(Duration d) {
    final int h = d.inHours;
    final int m = d.inMinutes.remainder(60);
    final int s = d.inSeconds.remainder(60);
    final String hh = h.toString().padLeft(2, '0');
    final String mm = m.toString().padLeft(2, '0');
    final String ss = s.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }

  void _openDetail(BuildContext ctx) {
    Navigator.of(ctx).push(
      MaterialPageRoute<void>(
        builder: (_) => RecipeDetailScreen(
          recipe: widget.recipe,
          isFavorite: false,
          onToggleFavorite: () {},
          isPremiumUser: false,
          onOpenPremium: () {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Icon(
              Icons.wb_sunny_rounded,
              color: AppColors.orangeSecondary,
              size: 18,
            ),
            const SizedBox(width: 6),
            Text(
              'Günün Yemeği',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            // Countdown
            StreamBuilder<Duration>(
              stream: _ticker,
              initialData: _remaining,
              builder: (BuildContext ctx, AsyncSnapshot<Duration> snap) {
                final String time = _fmt(snap.data ?? _remaining);
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.orangeSurface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.orangeSecondary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.timer_rounded,
                        size: 13,
                        color: AppColors.orangeSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        time,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.orangeSecondary,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => _openDetail(context),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              children: <Widget>[
                // Recipe image
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: widget.recipe.imageUrl != null
                      ? Image.network(
                          widget.recipe.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              _PlaceholderImage(color: AppColors.greenSurface),
                        )
                      : _PlaceholderImage(color: AppColors.greenSurface),
                ),
                // Gradient overlay
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.72),
                        ],
                        stops: const <double>[0.45, 1.0],
                      ),
                    ),
                  ),
                ),
                // Recipe info overlay
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          widget.recipe.name,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: <Widget>[
                            _RecipePill(
                              icon: Icons.schedule_rounded,
                              label: '\${widget.recipe.prepTimeMinutes} dk',
                            ),
                            const SizedBox(width: 8),
                            _RecipePill(
                              icon: Icons.star_rounded,
                              label: widget.recipe.rating.toStringAsFixed(1),
                            ),
                            const SizedBox(width: 8),
                            _RecipePill(
                              icon: Icons.restaurant_rounded,
                              label: widget.recipe.type,
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.greenPrimary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Tarife Git',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RecipePill extends StatelessWidget {
  const _RecipePill({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, color: Colors.white, size: 12),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderImage extends StatelessWidget {
  const _PlaceholderImage({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: color,
      child: const Center(
        child: Icon(
          Icons.restaurant_menu_rounded,
          size: 48,
          color: AppColors.greenPrimary,
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 102),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.23)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 6),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
          Text(title, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.badge,
    required this.title,
    required this.description,
    required this.icon,
    required this.buttonText,
    required this.onPressed,
    required this.useSecondaryButton,
  });

  final String badge;
  final String title;
  final String description;
  final IconData icon;
  final String buttonText;
  final VoidCallback onPressed;
  final bool useSecondaryButton;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.x2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.orangeSurface,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.orangeSecondary,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(
                  icon,
                  size: 28,
                  color: useSecondaryButton
                      ? AppColors.orangeSecondary
                      : AppColors.greenPrimary,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.x2),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.x1),
            Text(description, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.x2),
            SizedBox(
              width: double.infinity,
              child: useSecondaryButton
                  ? FilledButton(onPressed: onPressed, child: Text(buttonText))
                  : ElevatedButton(
                      onPressed: onPressed,
                      child: Text(buttonText),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumBanner extends StatelessWidget {
  const _PremiumBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.x2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: <Color>[AppColors.premiumGoldSoft, AppColors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: AppColors.premiumGold.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.workspace_premium_rounded,
            color: AppColors.premiumGold,
            size: 24,
          ),
          const SizedBox(width: AppSpacing.x1),
          Expanded(
            child: Text(
              'Premium ile yapay zekâ destekli haftalık menü planlarını da aktif edebilirsin.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({
    super.key,
    required this.recipes,
    required this.alwaysIngredients,
    required this.favorites,
    required this.onToggleFavorite,
    required this.isPremiumUser,
    required this.onOpenPremium,
  });

  final List<Recipe> recipes;
  final Set<String> alwaysIngredients;
  final Set<String> favorites;
  final ValueChanged<String> onToggleFavorite;
  final bool isPremiumUser;
  final VoidCallback onOpenPremium;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: <Widget>[
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.x2,
              vertical: 8,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const TabBar(
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: AppColors.white,
                unselectedLabelColor: AppColors.textSecondary,
                indicator: BoxDecoration(
                  color: AppColors.greenPrimary,
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
                tabs: <Tab>[
                  Tab(
                    icon: Icon(Icons.menu_book_rounded),
                    text: 'Yemekten Tarif',
                  ),
                  Tab(
                    icon: Icon(Icons.kitchen_rounded),
                    text: 'Malzemeden Tarif',
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              children: <Widget>[
                DishRecipeTab(
                  recipes: recipes,
                  favorites: favorites,
                  onToggleFavorite: onToggleFavorite,
                  isPremiumUser: isPremiumUser,
                  onOpenPremium: onOpenPremium,
                ),
                IngredientRecipeTab(
                  recipes: recipes,
                  alwaysIngredients: alwaysIngredients,
                  favorites: favorites,
                  onToggleFavorite: onToggleFavorite,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DishRecipeTab extends StatefulWidget {
  const DishRecipeTab({
    super.key,
    required this.recipes,
    required this.favorites,
    required this.onToggleFavorite,
    required this.isPremiumUser,
    required this.onOpenPremium,
  });

  final List<Recipe> recipes;
  final Set<String> favorites;
  final ValueChanged<String> onToggleFavorite;
  final bool isPremiumUser;
  final VoidCallback onOpenPremium;

  @override
  State<DishRecipeTab> createState() => _DishRecipeTabState();
}

class _DishRecipeTabState extends State<DishRecipeTab> {
  String _searchQuery = '';
  final Set<String> _selectedTypes = <String>{};
  final Set<String> _selectedMealTypes = <String>{};
  final Set<String> _selectedDurations = <String>{};
  final Set<String> _selectedHealthLabels = <String>{};

  final List<String> _availableTypes = <String>[
    'Ana Yemek',
    'Tatlı',
    'Tuzlu',
    'İçecek',
  ];
  final List<String> _availableMealTypes = <String>[
    'Kahvaltılık',
    'Öğle Yemeği',
    'Akşam Yemeği',
    'Ara Öğün',
  ];
  final List<String> _availableDurations = <String>[
    '0-15 dk',
    '15-45 dk',
    '45+ dk',
  ];
  final List<String> _availableHealthLabels = <String>[
    'Düşük Kalorili',
    'Yüksek Protein',
    'Diyet',
  ];

  void _openFilters() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            Widget buildFilterRow(
              String title,
              List<String> items,
              Set<String> selectedSet,
            ) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: items.map((String item) {
                        final bool isSelected = selectedSet.contains(item);
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(item),
                            selected: isSelected,
                            onSelected: (bool selected) {
                              setSheetState(() {
                                if (selected) {
                                  selectedSet.add(item);
                                } else {
                                  selectedSet.remove(item);
                                }
                              });
                              setState(() {});
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              );
            }

            return Padding(
              padding: const EdgeInsets.all(AppSpacing.x3).copyWith(
                bottom: MediaQuery.of(context).padding.bottom + AppSpacing.x2,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Filtrele',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.x3),
                  buildFilterRow('Türe Göre', _availableTypes, _selectedTypes),
                  const SizedBox(height: AppSpacing.x2),
                  buildFilterRow(
                    'Öğüne Göre',
                    _availableMealTypes,
                    _selectedMealTypes,
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  buildFilterRow(
                    'Süresine Göre',
                    _availableDurations,
                    _selectedDurations,
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  buildFilterRow(
                    'Sağlık & Kalori',
                    _availableHealthLabels,
                    _selectedHealthLabels,
                  ),
                  const SizedBox(height: AppSpacing.x3),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            setSheetState(() {
                              _selectedTypes.clear();
                              _selectedMealTypes.clear();
                              _selectedDurations.clear();
                              _selectedHealthLabels.clear();
                            });
                            setState(() {});
                          },
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Sıfırla'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Sonuçları Göster'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final String normalizedQuery = normalizeForSearch(_searchQuery);
    final List<Recipe> filteredRecipes = widget.recipes.where((Recipe recipe) {
      final bool matchesSearch =
          normalizedQuery.isEmpty ||
          normalizeForSearch(recipe.name).contains(normalizedQuery);
      final bool matchesType =
          _selectedTypes.isEmpty || _selectedTypes.contains(recipe.type);
      final bool matchesMeal =
          _selectedMealTypes.isEmpty ||
          _selectedMealTypes.contains(recipe.mealType);

      bool matchesDuration = _selectedDurations.isEmpty;
      if (!matchesDuration) {
        if (_selectedDurations.contains('0-15 dk') &&
            recipe.prepTimeMinutes <= 15) {
          matchesDuration = true;
        } else if (_selectedDurations.contains('15-45 dk') &&
            recipe.prepTimeMinutes > 15 &&
            recipe.prepTimeMinutes <= 45) {
          matchesDuration = true;
        } else if (_selectedDurations.contains('45+ dk') &&
            recipe.prepTimeMinutes > 45) {
          matchesDuration = true;
        }
      }

      bool matchesHealth = _selectedHealthLabels.isEmpty;
      if (!matchesHealth) {
        for (final String label in _selectedHealthLabels) {
          if (recipe.healthLabels.contains(label)) {
            matchesHealth = true;
            break;
          }
        }
      }

      return matchesSearch &&
          matchesType &&
          matchesMeal &&
          matchesDuration &&
          matchesHealth;
    }).toList();

    final bool hasActiveFilters =
        _selectedTypes.isNotEmpty ||
        _selectedMealTypes.isNotEmpty ||
        _selectedDurations.isNotEmpty ||
        _selectedHealthLabels.isNotEmpty;

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(AppSpacing.x2),
          child: Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  onChanged: (String value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Tarif ara...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    filled: true,
                    fillColor: AppColors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: AppColors.borderLight,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: AppColors.greenPrimary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.x2),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.greenPrimary,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppColors.greenPrimary.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: IconButton(
                  onPressed: _openFilters,
                  icon: const Icon(Icons.tune_rounded, color: AppColors.white),
                ),
              ),
            ],
          ),
        ),
        if (hasActiveFilters)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.x2,
            ).copyWith(bottom: AppSpacing.x2),
            child: SizedBox(
              width: double.infinity,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        avatar: const Icon(Icons.refresh_rounded, size: 16),
                        label: const Text('Sıfırla'),
                        onPressed: () {
                          setState(() {
                            _selectedTypes.clear();
                            _selectedMealTypes.clear();
                            _selectedDurations.clear();
                            _selectedHealthLabels.clear();
                          });
                        },
                      ),
                    ),
                    ..._selectedTypes.map(
                      (String type) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Chip(
                          label: Text(type),
                          onDeleted: () =>
                              setState(() => _selectedTypes.remove(type)),
                        ),
                      ),
                    ),
                    ..._selectedMealTypes.map(
                      (String meal) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Chip(
                          label: Text(meal),
                          onDeleted: () =>
                              setState(() => _selectedMealTypes.remove(meal)),
                        ),
                      ),
                    ),
                    ..._selectedDurations.map(
                      (String dur) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Chip(
                          label: Text(dur),
                          onDeleted: () =>
                              setState(() => _selectedDurations.remove(dur)),
                        ),
                      ),
                    ),
                    ..._selectedHealthLabels.map(
                      (String h) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Chip(
                          label: Text(h),
                          onDeleted: () =>
                              setState(() => _selectedHealthLabels.remove(h)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          child: filteredRecipes.isEmpty
              ? Center(
                  child: Text(
                    'Sonuç bulunamadı.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x2,
                    vertical: AppSpacing.x1,
                  ).copyWith(bottom: AppSpacing.x4),
                  itemCount: filteredRecipes.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.x2),
                  itemBuilder: (BuildContext context, int index) {
                    final Recipe recipe = filteredRecipes[index];
                    return _RecipeCard(
                      recipe: recipe,
                      isFavorite: widget.favorites.contains(recipe.name),
                      onToggleFavorite: () =>
                          widget.onToggleFavorite(recipe.name),
                      isPremiumUser: widget.isPremiumUser,
                      onOpenPremium: widget.onOpenPremium,
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({
    required this.recipe,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.isPremiumUser,
    required this.onOpenPremium,
  });

  final Recipe recipe;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final bool isPremiumUser;
  final VoidCallback onOpenPremium;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => RecipeDetailScreen(
              recipe: recipe,
              isFavorite: isFavorite,
              onToggleFavorite: onToggleFavorite,
              isPremiumUser: isPremiumUser,
              onOpenPremium: onOpenPremium,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Stack(
              children: <Widget>[
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  child: recipe.imageUrl != null
                      ? Image.network(
                          recipe.imageUrl!,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          height: 180,
                          width: double.infinity,
                          color: AppColors.greenSurface,
                          child: const Icon(
                            Icons.restaurant_menu_rounded,
                            size: 48,
                            color: AppColors.greenPrimary,
                          ),
                        ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: GestureDetector(
                    onTap: onToggleFavorite,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isFavorite
                            ? AppColors.orangeSecondary
                            : AppColors.textSecondary,
                        size: 22,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.star_rounded,
                          color: AppColors.premiumGold,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          recipe.rating.toString(),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.x2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          recipe.name,
                          style: Theme.of(context).textTheme.titleLarge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.x1),
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.timer_outlined,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${recipe.prepTimeMinutes} dk',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.local_dining_outlined,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        recipe.mealType,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.greenSurface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          recipe.type,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.greenPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class IngredientRecipeTab extends StatefulWidget {
  const IngredientRecipeTab({
    super.key,
    required this.recipes,
    required this.alwaysIngredients,
    required this.favorites,
    required this.onToggleFavorite,
  });

  final List<Recipe> recipes;
  final Set<String> alwaysIngredients;
  final Set<String> favorites;
  final ValueChanged<String> onToggleFavorite;

  @override
  State<IngredientRecipeTab> createState() => _IngredientRecipeTabState();
}

class _IngredientRecipeTabState extends State<IngredientRecipeTab> {
  late final List<String> _allIngredients;
  final Set<String> _selectedIngredients = <String>{};
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _allIngredients =
        widget.recipes
            .expand((Recipe recipe) => recipe.requiredIngredients)
            .toSet()
            .toList()
          ..sort();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _addIngredient(String ingredient) {
    setState(() {
      _selectedIngredients.add(ingredient);
      _searchController.clear();
      _searchQuery = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final Set<String> availableIngredients = <String>{
      ...widget.alwaysIngredients,
      ..._selectedIngredients,
    };

    final List<String> selectableIngredients = _allIngredients
        .where(
          (String ingredient) => !widget.alwaysIngredients.contains(ingredient),
        )
        .toList();

    final String normalizedQuery = normalizeForSearch(_searchQuery);
    final List<String> suggestions =
        normalizedQuery.isEmpty
              ? <String>[]
              : selectableIngredients
                    .where(
                      (String ingredient) =>
                          !_selectedIngredients.contains(ingredient) &&
                          normalizeForSearch(
                            ingredient,
                          ).contains(normalizedQuery),
                    )
                    .toList()
          ..sort();

    final List<Recipe> possibleRecipes = widget.recipes
        .where(
          (Recipe recipe) => recipe.requiredIngredients
              .difference(availableIngredients)
              .isEmpty,
        )
        .toList();

    final List<_SingleMissingSuggestion> singleMissingSuggestions =
        widget.recipes
            .map((Recipe recipe) {
              final Set<String> missing = recipe.requiredIngredients.difference(
                availableIngredients,
              );
              if (missing.length != 1) {
                return null;
              }
              return _SingleMissingSuggestion(
                recipe: recipe,
                missingIngredient: missing.first,
              );
            })
            .whereType<_SingleMissingSuggestion>()
            .toList()
          ..sort((a, b) => a.recipe.name.compareTo(b.recipe.name));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.x2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.x2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Malzemelerini ara, ekle ve tarifleri bul',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.x1),
                  Text(
                    'Ek malzemeleri arama ile ekle. Sistem, eldeki malzemelere göre anında sonuçları çıkarır.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  Text(
                    'Her zaman var sayılanlar',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: AppSpacing.x1),
                  Wrap(
                    spacing: AppSpacing.x1,
                    runSpacing: AppSpacing.x1,
                    children: widget.alwaysIngredients
                        .map(
                          (String ingredient) => Chip(
                            avatar: const Icon(
                              Icons.home_rounded,
                              size: 17,
                              color: AppColors.greenPrimary,
                            ),
                            label: Text(titleCaseTr(ingredient)),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  Text(
                    'Ek malzeme ara',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: AppSpacing.x1),
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: 'Örn. domates, salça, soğan',
                      suffixIcon: _searchQuery.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                              },
                            ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x1),
                  AnimatedSize(
                    duration: AppDurations.quick,
                    curve: Curves.easeOut,
                    child: _searchQuery.trim().isEmpty
                        ? Text(
                            'Yukarıdaki alana malzeme adı yazarak ekleme yapabilirsin.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          )
                        : suggestions.isEmpty
                        ? Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.inputFill,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderLight),
                            ),
                            child: Text(
                              'Aramana uygun ek malzeme bulunamadı.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          )
                        : Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderLight),
                            ),
                            child: Column(
                              children: suggestions.take(6).map((
                                String ingredient,
                              ) {
                                return ListTile(
                                  dense: true,
                                  title: Text(titleCaseTr(ingredient)),
                                  trailing: const Icon(
                                    Icons.add_circle_rounded,
                                    color: AppColors.greenPrimary,
                                  ),
                                  onTap: () => _addIngredient(ingredient),
                                );
                              }).toList(),
                            ),
                          ),
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  Text(
                    'Eklenen ek malzemeler',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: AppSpacing.x1),
                  if (_selectedIngredients.isEmpty)
                    Text(
                      'Henüz ek malzeme seçmedin.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    )
                  else
                    Wrap(
                      spacing: AppSpacing.x1,
                      runSpacing: AppSpacing.x1,
                      children: _selectedIngredients
                          .map(
                            (String ingredient) => InputChip(
                              label: Text(titleCaseTr(ingredient)),
                              onDeleted: () {
                                setState(() {
                                  _selectedIngredients.remove(ingredient);
                                });
                              },
                            ),
                          )
                          .toList(),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.x3),
          Text(
            'Yapabileceklerin',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.x1),
          if (possibleRecipes.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.x2),
                child: Text(
                  'Seçili malzemelerle şu an birebir tarif yok. Biraz daha malzeme eklemeyi dene.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            )
          else
            ...possibleRecipes.map(
              (Recipe recipe) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.x1),
                child: _RecipeResultCard(
                  recipe: recipe,
                  isFavorite: widget.favorites.contains(recipe.name),
                  subtitle:
                      '${recipe.requiredIngredients.length} malzeme ile hazır',
                  onFavoriteTap: () => widget.onToggleFavorite(recipe.name),
                ),
              ),
            ),
          if (singleMissingSuggestions.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.x3),
            Text(
              'Tek ek malzeme ile yapabileceklerin',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.x1),
            ...singleMissingSuggestions.map(
              (_SingleMissingSuggestion suggestion) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.x1),
                child: _SuggestionCard(suggestion: suggestion),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SingleMissingSuggestion {
  const _SingleMissingSuggestion({
    required this.recipe,
    required this.missingIngredient,
  });

  final Recipe recipe;
  final String missingIngredient;
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.suggestion});

  final _SingleMissingSuggestion suggestion;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.x2),
      decoration: BoxDecoration(
        color: AppColors.orangeSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.orangeSecondary.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.lightbulb_rounded, color: AppColors.orangeSecondary),
          const SizedBox(width: AppSpacing.x1),
          Expanded(
            child: Text(
              '${titleCaseTr(suggestion.missingIngredient)} da varsa ${suggestion.recipe.name} yapabilirsin.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecipeResultCard extends StatelessWidget {
  const _RecipeResultCard({
    required this.recipe,
    required this.isFavorite,
    required this.subtitle,
    required this.onFavoriteTap,
  });

  final Recipe recipe;
  final bool isFavorite;
  final String subtitle;
  final VoidCallback onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _RatingBadge(rating: recipe.rating),
            const SizedBox(width: AppSpacing.x1),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    recipe.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            IconButton(
              onPressed: onFavoriteTap,
              icon: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: isFavorite
                    ? AppColors.orangeSecondary
                    : AppColors.greenPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.yellowAccent.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.star_rounded,
            size: 15,
            color: AppColors.yellowAccent,
          ),
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}

class FavoriteRecipesPage extends StatelessWidget {
  const FavoriteRecipesPage({
    super.key,
    required this.recipes,
    required this.favorites,
    required this.onToggleFavorite,
    required this.isPremiumUser,
    required this.onOpenPremium,
  });

  final List<Recipe> recipes;
  final Set<String> favorites;
  final ValueChanged<String> onToggleFavorite;
  final bool isPremiumUser;
  final VoidCallback onOpenPremium;

  @override
  Widget build(BuildContext context) {
    final List<Recipe> favoriteRecipes = recipes
        .where((Recipe recipe) => favorites.contains(recipe.name))
        .toList();

    if (favoriteRecipes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.x3),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.orangeSurface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.favorite_border_rounded,
                  color: AppColors.orangeSecondary,
                  size: 34,
                ),
              ),
              const SizedBox(height: AppSpacing.x2),
              Text(
                'Henüz favori tarifin yok.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.x1),
              Text(
                'Keşfet sekmesinden beğendiğin tarifleri favori tariflerine ekleyebilirsin.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: <Widget>[
        // Favori limit bilgilendirmesi
        if (!isPremiumUser)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.x2,
              AppSpacing.x2,
              AppSpacing.x2,
              0,
            ),
            child: GestureDetector(
              onTap: onOpenPremium,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.orangeSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.orangeSecondary.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.favorite_rounded,
                      size: 16,
                      color: AppColors.orangeSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${favorites.length} / 5 favori kullanıldı • Sınırsız için Premium\'a geç',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: AppColors.orangeSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: AppColors.orangeSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.x2),
            itemBuilder: (BuildContext context, int index) {
              final Recipe recipe = favoriteRecipes[index];
              return _RecipeResultCard(
                recipe: recipe,
                isFavorite: true,
                subtitle: '${recipe.baseServings} kişilik temel tarif',
                onFavoriteTap: () => onToggleFavorite(recipe.name),
              );
            },
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.x1),
            itemCount: favoriteRecipes.length,
          ),
        ),
      ],
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.alwaysIngredients,
    required this.dietaryHabits,
    required this.allergies,
    required this.onLogout,
    required this.isPremiumUser,
    required this.onOpenSettings,
  });

  final Set<String> alwaysIngredients;
  final List<String> dietaryHabits;
  final List<String> allergies;
  final VoidCallback onLogout;
  final bool isPremiumUser;
  final VoidCallback onOpenSettings;

  // Groups a flat list into rows of [n] items
  List<List<String>> _chunk(List<String> list, int size) {
    final List<List<String>> chunks = <List<String>>[];
    for (int i = 0; i < list.length; i += size) {
      chunks.add(
        list.sublist(i, i + size > list.length ? list.length : i + size),
      );
    }
    return chunks;
  }

  // Sorts by length desc so long + short + short fit nicely on one row
  List<String> _sortForBalance(List<String> list) {
    final List<String> copy = List<String>.from(list);
    // Interleave long and short items
    copy.sort((String a, String b) => b.length.compareTo(a.length));
    final List<String> result = <String>[];
    int left = 0;
    int right = copy.length - 1;
    bool toggle = true;
    while (left <= right) {
      if (toggle) {
        result.add(copy[left++]);
      } else {
        result.add(copy[right--]);
      }
      toggle = !toggle;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final List<String> pantry = _sortForBalance(alwaysIngredients.toList());
    final List<List<String>> pantryRows = _chunk(pantry, 3);
    final User? user = Supabase.instance.client.auth.currentUser;
    final String userEmail = user?.email ?? 'kullanici@tarifavcisi.com';
    final String userName =
        (user?.userMetadata?['full_name'] as String?) ?? 'Tarif Avcısı Üyesi';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.x2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _BlinkingPremiumBorderContainer(
            isPremium: isPremiumUser,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.x2),
              child: Row(
                children: <Widget>[
                  const CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.greenPrimary,
                    child: Icon(
                      Icons.person_rounded,
                      size: 36,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.x2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          userName,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          userEmail,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          if (isPremiumUser) ...<Widget>[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.x2),
              decoration: BoxDecoration(
                color: AppColors.premiumGoldSoft,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.premiumGold.withValues(alpha: 0.55),
                ),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.workspace_premium_rounded,
                    color: AppColors.premiumGold,
                    size: 24,
                  ),
                  const SizedBox(width: AppSpacing.x1),
                  Expanded(
                    child: Text(
                      'Premium ile kişiselleştirilmiş tarif akışları ve akıllı alışveriş listesi açılır.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.x2),
          ],
          // ── Yeme Alışkanlıkları & Alerjiler ──────────────────
          if (dietaryHabits.isNotEmpty || allergies.isNotEmpty) ...<Widget>[
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.x2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.restaurant_menu_rounded,
                          color: AppColors.orangeSecondary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Beslenme Profili',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    if (dietaryHabits.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.x2),
                      Text(
                        'Yeme Alışkanlıkları',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x1),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: dietaryHabits
                            .map(
                              (String h) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.greenSurface,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppColors.greenPrimary.withValues(
                                      alpha: 0.35,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    const Icon(
                                      Icons.eco_rounded,
                                      size: 14,
                                      color: AppColors.greenPrimary,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      h,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color: AppColors.greenPrimary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    if (allergies.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.x2),
                      Text(
                        'Alerjiler',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x1),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: allergies
                            .map(
                              (String a) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: Colors.red.shade200,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Icon(
                                      Icons.warning_amber_rounded,
                                      size: 14,
                                      color: Colors.red.shade600,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      a,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color: Colors.red.shade700,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.x2),
          ],
          // ── Her Zaman Olan Malzemeler ─────────────────────────
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.x2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.kitchen_rounded,
                        color: AppColors.greenPrimary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Her zaman olan malzemeler',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  // 3 items per row
                  Column(
                    children: pantryRows
                        .map(
                          (List<String> row) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: row.asMap().entries.map((
                                MapEntry<int, String> entry,
                              ) {
                                final String ingredient = entry.value;
                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      right: entry.key < row.length - 1 ? 6 : 0,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 9,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.greenSurface,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          const Icon(
                                            Icons.check_circle_rounded,
                                            size: 14,
                                            color: AppColors.greenPrimary,
                                          ),
                                          const SizedBox(width: 5),
                                          Flexible(
                                            child: Text(
                                              titleCaseTr(ingredient),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelSmall
                                                  ?.copyWith(
                                                    color:
                                                        AppColors.textPrimary,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                              // pad empty slots if last row has < 3
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onOpenSettings,
              icon: const Icon(Icons.settings_rounded),
              label: const Text('Ayarlar'),
            ),
          ),
          const SizedBox(height: AppSpacing.x1),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Alışveriş listesi özelliği yakında burada.'),
                  ),
                );
              },
              icon: const Icon(Icons.shopping_bag_rounded),
              label: const Text('Alışveriş Listesi Başlat'),
            ),
          ),
          const SizedBox(height: AppSpacing.x1),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: AppColors.white,
              ),
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (BuildContext ctx) => AlertDialog(
                    actionsAlignment: MainAxisAlignment.center,
                    title: const Text('Çıkış Yap'),
                    content: const Text(
                      'Çıkış yapmak istediğinize emin misiniz?',
                    ),
                    actions: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: const Text('İptal'),
                          ),
                          const SizedBox(width: 16),
                          TextButton(
                            onPressed: () {
                              Navigator.of(ctx).pop();
                              onLogout();
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red.shade600,
                            ),
                            child: const Text('Çıkış Yap'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Çıkış Yap'),
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _darkMode = false;
  bool _hapticFeedback = true;
  bool _keepScreenOn = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.x2),
        children: <Widget>[
          Text(
            'Donanım ve Görünüm',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.greenPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.x1),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: <Widget>[
                SwitchListTile(
                  title: const Text('Karanlık Tema'),
                  subtitle: const Text('Arayüzü koyu renklere geçirir.'),
                  value: _darkMode,
                  activeThumbColor: AppColors.greenPrimary,
                  onChanged: (bool value) {
                    setState(() {
                      _darkMode = value;
                    });
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Titreşim (Haptic)'),
                  subtitle: const Text(
                    'Tarif adımlarında dokunma hissi verir.',
                  ),
                  value: _hapticFeedback,
                  activeThumbColor: AppColors.greenPrimary,
                  onChanged: (bool value) {
                    setState(() {
                      _hapticFeedback = value;
                    });
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Ekranı Açık Tut'),
                  subtitle: const Text(
                    'Yemek yaparken ekranın kapanmasını engeller.',
                  ),
                  value: _keepScreenOn,
                  activeThumbColor: AppColors.greenPrimary,
                  onChanged: (bool value) {
                    setState(() {
                      _keepScreenOn = value;
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Ayarlar kaydedildi.')),
              );
            },
            icon: const Icon(Icons.save_rounded),
            label: const Text('Ayarları Kaydet'),
          ),
        ],
      ),
    );
  }
}

class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yardım Merkezi')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.x2),
        children: <Widget>[
          const Card(
            child: ExpansionTile(
              title: Text('Nasıl malzemelerime özel tarif bulabilirim?'),
              childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: <Widget>[
                Text(
                  'Keşfet > Malzemeden Tarif sekmesine geçin. Ek malzeme alanında arama yapıp elinizdeki malzemeleri ekleyin. Uygulama otomatik olarak yapılabilir tarifleri ve tek eksik malzeme önerilerini listeleyecektir.',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x1),
          const Card(
            child: ExpansionTile(
              title: Text(
                'Tarifi Başlat özelliğini tekrar kullanmam için ne kadar beklemem gerek?',
              ),
              childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: <Widget>[
                Text(
                  'Ücretsiz kullanıcılarımız bu özelliği 48 saatte bir kullanabilmektedir. Sınırsız erişim ve kesintisiz deneyim için Premium\'a geçebilirsiniz.',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x1),
          const Card(
            child: ExpansionTile(
              title: Text('Nasıl Premium üye olurum?'),
              childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: <Widget>[
                Text(
                  'Yan menüdeki Premium sekmesine tıklayarak ayrıcalıkları görebilir ve kolayca üye olabilirsiniz. Premium üyeliğin fiyatı sadece 65.99₺\'dir.',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x1),
          const Card(
            child: ExpansionTile(
              title: Text('Tariflerin püf noktalarını nasıl görebilirim?'),
              childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: <Widget>[
                Text(
                  'Profesyonel ipuçları ve şefin püf noktaları Premium üyelerimize özeldir. Kilidi açmak için Premium sayfasını ziyaret edebilirsiniz.',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x1),
          const Card(
            child: ExpansionTile(
              title: Text('Akıllı market listesi ne işe yarar?'),
              childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: <Widget>[
                Text(
                  'Premium üyelerimize özel bu özellik sayesinde, haftalık menü planınıza veya seçtiğiniz tariflere göre otomatik alışveriş listeleri oluşturulur. İhtiyacınız olan malzemeleri tek dokunuşla yönetebilirsiniz.',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x1),
          const Card(
            child: ExpansionTile(
              title: Text('Porsiyonları nasıl ayarlayabilirim?'),
              childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: <Widget>[
                Text(
                  'Tarif detay ekranında yer alan porsiyon kısmından kişi sayısını artırıp azaltabilirsiniz. Malzeme miktarları, seçtiğiniz kişi sayısına göre anında otomatik olarak ölçeklenir.',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x1),
          const Card(
            child: ExpansionTile(
              title: Text('Favori tariflerime nasıl ulaşabilirim?'),
              childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: <Widget>[
                Text(
                  'Yan menüden "Favori Tarifler" sekmesine tıklayarak, kalp ikonuna basıp kaydettiğiniz tüm tariflere kolayca ulaşabilirsiniz.',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x1),
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.mail_rounded,
                color: AppColors.greenPrimary,
              ),
              title: const Text('Destek ile iletişim'),
              subtitle: const Text('Atakstudios2025@gmail.com'),
              trailing: const Icon(Icons.open_in_new_rounded),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('E-posta uygulaması açılıyor...'),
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

class PremiumPage extends StatelessWidget {
  const PremiumPage({super.key, required this.isPremiumUser});

  final bool isPremiumUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Premium')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.x2),
        child: Column(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(AppSpacing.x3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: <Color>[AppColors.premiumGoldSoft, AppColors.white],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: AppColors.premiumGold.withValues(alpha: 0.55),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const AppLogo(size: 72, showPremiumRing: true),
                  const SizedBox(height: AppSpacing.x2),
                  Text(
                    'Tarif Avcısı Premium',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.x1),
                  Text(
                    'Daha kişisel öneriler, akıllı planlama ve hızlı mutfak akışları için premium katmanı aç.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.x2),
            const Card(
              child: _PremiumFeatureTile(
                icon: Icons.calendar_month_rounded,
                title: 'Haftalık menü planı',
                subtitle: 'Malzemeye göre otomatik plan oluşturma.',
              ),
            ),
            const SizedBox(height: AppSpacing.x1),
            const Card(
              child: _PremiumFeatureTile(
                icon: Icons.restaurant_menu_rounded,
                title: 'Dünyaca ünlü şeflerden 500+ özel tarif',
                subtitle:
                    'Profesyonel teknikler ve imza tabaklarla gelişmiş içerik.',
              ),
            ),
            const SizedBox(height: AppSpacing.x1),
            const Card(
              child: _PremiumFeatureTile(
                icon: Icons.shopping_cart_checkout_rounded,
                title: 'Akıllı market listesi oluşturma',
                subtitle:
                    'Seçtiğin menüye göre otomatik liste üret, tek dokunuşla yönet.',
              ),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: () {
                if (isPremiumUser) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Premium hesabın zaten aktif.'),
                    ),
                  );
                  return;
                }

                Navigator.of(context).pop(true);
              },
              icon: const Icon(Icons.workspace_premium_rounded),
              label: Text(isPremiumUser ? 'Premium Aktif' : 'Premium Satın Al'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumFeatureTile extends StatelessWidget {
  const _PremiumFeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 6),
            leading: Icon(icon, color: AppColors.premiumGold),
            title: Text(title),
            subtitle: Text(subtitle),
          ),
        ),
        const Positioned(top: 4, left: 4, child: _BlinkingPremiumStar()),
      ],
    );
  }
}

class _BlinkingPremiumStar extends StatefulWidget {
  const _BlinkingPremiumStar();

  @override
  State<_BlinkingPremiumStar> createState() => _BlinkingPremiumStarState();
}

class _BlinkingPremiumStarState extends State<_BlinkingPremiumStar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(
        begin: 0.35,
        end: 1,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut)),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: AppColors.premiumGold.withValues(alpha: 0.65),
          ),
        ),
        child: const Icon(
          Icons.star_rounded,
          size: 18,
          color: AppColors.premiumGold,
        ),
      ),
    );
  }
}

class NotificationSettingsSheet extends StatefulWidget {
  const NotificationSettingsSheet({super.key});

  @override
  State<NotificationSettingsSheet> createState() =>
      _NotificationSettingsSheetState();
}

class _NotificationSettingsSheetState extends State<NotificationSettingsSheet> {
  bool _recipeReminder = true;
  bool _shoppingReminder = false;
  bool _recipeOfTheDay = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.x2,
        right: AppSpacing.x2,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.x2,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Bildirim Tercihleri',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.x1),
          Text(
            'Hangi bildirimleri almak istediğini seçebilirsin.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.x2),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Tarif hazırlık hatırlatmaları'),
            value: _recipeReminder,
            onChanged: (bool value) {
              setState(() {
                _recipeReminder = value;
              });
            },
            activeThumbColor: AppColors.greenPrimary,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Alışveriş listesi hatırlatmaları'),
            value: _shoppingReminder,
            onChanged: (bool value) {
              setState(() {
                _shoppingReminder = value;
              });
            },
            activeThumbColor: AppColors.greenPrimary,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Günün Tarifi Bildirimi'),
            value: _recipeOfTheDay,
            onChanged: (bool value) {
              setState(() {
                _recipeOfTheDay = value;
              });
            },
            activeThumbColor: AppColors.greenPrimary,
          ),
          const SizedBox(height: AppSpacing.x1),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Bildirim tercihleri güncellendi.'),
                  ),
                );
              },
              child: const Text('Kaydet'),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlinkingPremiumBorderContainer extends StatefulWidget {
  const _BlinkingPremiumBorderContainer({
    required this.child,
    required this.isPremium,
  });

  final Widget child;
  final bool isPremium;

  @override
  State<_BlinkingPremiumBorderContainer> createState() =>
      _BlinkingPremiumBorderContainerState();
}

class _BlinkingPremiumBorderContainerState
    extends State<_BlinkingPremiumBorderContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    if (widget.isPremium) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(_BlinkingPremiumBorderContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPremium != oldWidget.isPremium) {
      if (widget.isPremium) {
        _controller.repeat(reverse: true);
      } else {
        _controller.stop();
        _controller.reset();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isPremium) {
      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
        color: AppColors.white,
        child: widget.child,
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        return Stack(
          children: <Widget>[
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.premiumGold.withValues(
                    alpha: 0.3 + 0.7 * _controller.value,
                  ),
                  width: 1.5,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.premiumGold.withValues(
                      alpha: 0.15 * _controller.value,
                    ),
                    blurRadius: 8,
                    spreadRadius: 2 * _controller.value,
                  ),
                ],
              ),
              child: child,
            ),
            const Positioned(top: 12, right: 12, child: _BlinkingPremiumStar()),
          ],
        );
      },
      child: widget.child,
    );
  }
}
