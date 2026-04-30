import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';

import '../../core/models/recipe.dart';
import '../../core/services/recipe_execution_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/text_utils.dart';
import 'recipe_execution_screen.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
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
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late int _servings;
  RecipeExecutionService? _executionService;
  Duration? _remainingCooldown;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _servings = widget.recipe.baseServings;
    _initService();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  Future<void> _initService() async {
    final RecipeExecutionService service = await RecipeExecutionService.init();
    if (mounted) {
      setState(() {
        _executionService = service;
      });
      _checkCooldown();
    }
  }

  void _checkCooldown() {
    if (_executionService == null) {
      return;
    }
    final Duration? cooldown = _executionService!.getRemainingCooldown();
    if (mounted) {
      setState(() {
        _remainingCooldown = cooldown;
      });
      if (cooldown != null && !widget.isPremiumUser) {
        _cooldownTimer?.cancel();
        _cooldownTimer = Timer.periodic(const Duration(minutes: 1), (_) {
          _checkCooldown();
        });
      } else {
        _cooldownTimer?.cancel();
      }
    }
  }

  void _changeServings(int delta) {
    setState(() {
      _servings = (_servings + delta).clamp(1, 12);
    });
  }

  Future<void> _handleStartRecipe() async {
    if (widget.isPremiumUser) {
      _startExecution();
      return;
    }

    if (_remainingCooldown != null) {
      // Locked out
      widget.onOpenPremium();
      return;
    }

    // Free user, first time or cooled down. Show dialog
    final bool? proceed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Premium Özellik'),
          content: const Text(
            '"Tarife Başla" özelliğini ücretsiz planınızda her 48 saatte bir kez kullanabilirsiniz.\n\nSınırsız kullanım ve tüm özellikler için Premium\'a geçin!',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Vazgeç', style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: const Text('Tarife Başla'),
            ),
          ],
        );
      },
    );

    if (proceed == true && _executionService != null) {
      await _executionService!.recordExecution();
      _checkCooldown();
      _startExecution();
    }
  }

  void _startExecution() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => RecipeExecutionScreen(recipe: widget.recipe),
    ));
  }

  String _formatCooldown(Duration duration) {
    final int hours = duration.inHours;
    final int minutes = duration.inMinutes.remainder(60);
    return '$hours saat $minutes dakika sonra kullanılabilir';
  }

  @override
  Widget build(BuildContext context) {
    final double factor = _servings / widget.recipe.baseServings;
    final bool isLocked = !widget.isPremiumUser && _remainingCooldown != null;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: AppColors.greenPrimary,
            foregroundColor: AppColors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: widget.recipe.imageUrl != null
                  ? Image.network(
                      widget.recipe.imageUrl!,
                      fit: BoxFit.cover,
                    )
                  : Container(color: AppColors.greenPrimary),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.x3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          widget.recipe.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      IconButton(
                        onPressed: widget.onToggleFavorite,
                        icon: Icon(
                          widget.isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: widget.isFavorite
                              ? AppColors.orangeSecondary
                              : AppColors.textSecondary,
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.x1),
                  Row(
                    children: <Widget>[
                      const Icon(Icons.star_rounded, color: AppColors.premiumGold, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        widget.recipe.rating.toString(),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(width: AppSpacing.x2),
                      const Icon(Icons.timer_rounded, color: AppColors.textSecondary, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.recipe.prepTimeMinutes} dk',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(width: AppSpacing.x2),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.greenSurface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          widget.recipe.type,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.greenPrimary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.x3),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.x2),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: <Widget>[
                        Text(
                          'Porsiyon',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Spacer(),
                        _ServingsBtn(icon: Icons.remove_rounded, onPressed: () => _changeServings(-1)),
                        const SizedBox(width: AppSpacing.x2),
                        Text(
                          '$_servings',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.greenPrimary),
                        ),
                        const SizedBox(width: AppSpacing.x2),
                        _ServingsBtn(icon: Icons.add_rounded, onPressed: () => _changeServings(1)),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x3),
                  Text('Malzemeler', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.x1),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: <BoxShadow>[
                        BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
                      ],
                    ),
                    padding: const EdgeInsets.all(AppSpacing.x2),
                    child: Column(
                      children: widget.recipe.ingredients.entries.map((MapEntry<String, IngredientMeasure> entry) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: <Widget>[
                              const Icon(Icons.circle, size: 8, color: AppColors.orangeSecondary),
                              const SizedBox(width: AppSpacing.x2),
                              Expanded(
                                child: Text(titleCaseTr(entry.key), style: Theme.of(context).textTheme.bodyLarge),
                              ),
                              Text(
                                entry.value.scaledText(factor),
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x3),
                  Text('Hazırlama Adımları', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.x1),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: <BoxShadow>[
                        BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
                      ],
                    ),
                    padding: const EdgeInsets.all(AppSpacing.x2),
                    child: Column(
                      children: widget.recipe.steps.asMap().entries.map((MapEntry<int, RecipeStep> entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.x2),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Container(
                                width: 28,
                                height: 28,
                                alignment: Alignment.center,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.greenPrimary,
                                ),
                                child: Text(
                                  '${entry.key + 1}',
                                  style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w800),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.x2),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(entry.value.description, style: Theme.of(context).textTheme.bodyLarge),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  if (widget.recipe.tips.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.x3),
                    Text('Tarifin Püf Noktaları', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.x1),
                    _PremiumTipsSection(
                      tips: widget.recipe.tips,
                      isPremiumUser: widget.isPremiumUser,
                      onOpenPremium: widget.onOpenPremium,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.x4),
                  
                  // Start Recipe Button
                  if (_executionService == null)
                    const Center(child: CircularProgressIndicator())
                  else if (isLocked)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _handleStartRecipe, // Opens premium page
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.borderLight,
                          foregroundColor: AppColors.textSecondary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.lock_clock_rounded, color: AppColors.textSecondary),
                        label: Text(
                          _formatCooldown(_remainingCooldown!),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _handleStartRecipe,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Tarife Başla', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                    
                  const SizedBox(height: AppSpacing.x4),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PremiumTipsSection extends StatelessWidget {
  const _PremiumTipsSection({
    required this.tips,
    required this.isPremiumUser,
    required this.onOpenPremium,
  });

  final List<String> tips;
  final bool isPremiumUser;
  final VoidCallback onOpenPremium;

  @override
  Widget build(BuildContext context) {
    if (isPremiumUser) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.premiumGoldSoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.premiumGold.withValues(alpha: 0.5)),
        ),
        padding: const EdgeInsets.all(AppSpacing.x2),
        child: Column(
          children: tips.map((String tip) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.x1),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Icon(Icons.star_rounded, color: AppColors.premiumGold, size: 16),
                  ),
                  const SizedBox(width: AppSpacing.x1),
                  Expanded(
                    child: Text(
                      tip,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      );
    }

    return GestureDetector(
      onTap: onOpenPremium,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: <Widget>[
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(AppSpacing.x2),
              child: Column(
                children: tips.map((String tip) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.x1),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Padding(
                          padding: EdgeInsets.only(top: 3),
                          child: Icon(Icons.star_rounded, color: AppColors.textSecondary, size: 16),
                        ),
                        const SizedBox(width: AppSpacing.x1),
                        Expanded(
                          child: Text(
                            tip,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Container(
                  color: AppColors.white.withValues(alpha: 0.5),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(Icons.lock_rounded, color: AppColors.premiumGold, size: 36),
                      const SizedBox(height: AppSpacing.x1),
                      Text(
                        'Püf Noktaları Gizli',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Görüntülemek için Premium\'a geç',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServingsBtn extends StatelessWidget {
  const _ServingsBtn({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.greenSurface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        icon: Icon(icon, color: AppColors.greenPrimary, size: 22),
      ),
    );
  }
}
