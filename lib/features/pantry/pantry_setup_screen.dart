import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/text_utils.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/gradient_backdrop.dart';

class PantrySetupScreen extends StatefulWidget {
  const PantrySetupScreen({super.key, required this.onCompleted});

  final ValueChanged<Set<String>> onCompleted;

  @override
  State<PantrySetupScreen> createState() => _PantrySetupScreenState();
}

class _PantrySetupScreenState extends State<PantrySetupScreen> {
  static const Map<String, List<String>> _relatedIngredients =
      <String, List<String>>{
        'tuz': <String>['un', 'şeker', 'pul biber', 'karabiber'],
        'şeker': <String>['un', 'tarçın', 'vanilin', 'tereyağı'],
        'ayçiçek yağı': <String>['zeytinyağı', 'tereyağı', 'soğan', 'salça'],
        'domates': <String>['soğan', 'sarımsak', 'salça', 'biber'],
        'yumurta': <String>['peynir', 'maydanoz', 'karabiber', 'tereyağı'],
        'zeytinyağı': <String>['limon', 'sarımsak', 'kekik', 'karabiber'],
        'soğan': <String>['sarımsak', 'salça', 'kimyon', 'pul biber'],
        'salça': <String>['domates', 'sarımsak', 'kimyon', 'nane'],
      };

  static const List<String> _allIngredients = <String>[
    'tuz',
    'şeker',
    'ayçiçek yağı',
    'zeytinyağı',
    'un',
    'pirinç',
    'makarna',
    'karabiber',
    'kırmızı biber',
    'pul biber',
    'kimyon',
    'nane',
    'kekik',
    'tarçın',
    'vanilin',
    'salça',
    'soğan',
    'sarımsak',
    'domates',
    'yumurta',
    'tereyağı',
    'peynir',
    'yoğurt',
    'maydanoz',
    'limon',
    'biber',
    'patates',
    'havuç',
    'nohut',
    'mercimek',
    'süt',
  ];

  final Set<String> _selected = <String>{'tuz', 'şeker', 'ayçiçek yağı'};
  final Set<String> _visibleOptions = <String>{
    'tuz',
    'şeker',
    'ayçiçek yağı',
    'un',
    'pirinç',
    'makarna',
    'yumurta',
    'süt',
    'soğan',
    'salça',
    'domates',
    'zeytinyağı',
    'tereyağı',
  };
  final Set<String> _freshlyRevealed = <String>{};
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });

    for (final String item in _selected) {
      _revealRelatedIngredients(item);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Set<String> _revealRelatedIngredients(String ingredient) {
    final List<String> related = _relatedIngredients[ingredient] ?? <String>[];
    final Set<String> newlyRevealed = related
        .where((String item) => !_visibleOptions.contains(item))
        .toSet();
    _visibleOptions.addAll(related);
    return newlyRevealed;
  }

  void _toggleIngredient(String ingredient, bool selected) {
    setState(() {
      if (selected) {
        _selected.add(ingredient);
        _visibleOptions.add(ingredient);
        _freshlyRevealed
          ..clear()
          ..addAll(_revealRelatedIngredients(ingredient));
      } else {
        _selected.remove(ingredient);
      }
    });
  }

  void _selectFromSearch(String ingredient) {
    setState(() {
      _visibleOptions.add(ingredient);
      _selected.add(ingredient);
      _freshlyRevealed
        ..clear()
        ..addAll(_revealRelatedIngredients(ingredient));
      _searchController.clear();
      _searchQuery = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<String> visibleList = _visibleOptions.toList()..sort();
    final String normalizedQuery = normalizeForSearch(_searchQuery);

    final List<String> searchSuggestions =
        normalizedQuery.isEmpty
              ? <String>[]
              : _allIngredients
                    .where(
                      (String ingredient) =>
                          !_selected.contains(ingredient) &&
                          normalizeForSearch(
                            ingredient,
                          ).contains(normalizedQuery),
                    )
                    .toList()
          ..sort();

    return Scaffold(
      appBar: AppBar(title: const Text('İlk Kurulum')),
      body: Stack(
        children: <Widget>[
          const GradientBackdrop(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.x3),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const AppLogo(size: 52, showPremiumRing: true),
                          const SizedBox(width: AppSpacing.x2),
                          Expanded(
                            child: Text(
                              'Evde sürekli bulunan malzemeleri seç',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.x1),
                      Text(
                        'Seçtikçe yeni öneriler açılır. Örneğin ayçiçek yağı seçince zeytinyağı ve tereyağı da önerilir.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.x3),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.x2),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Malzeme Ara',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppSpacing.x1),
                              TextField(
                                controller: _searchController,
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.search_rounded),
                                  hintText: 'Örn. domates, pul biber, sarımsak',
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
                                child: _searchQuery.isEmpty
                                    ? Text(
                                        'Arama yaparak yeni malzeme ekleyebilirsin.',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium,
                                      )
                                    : searchSuggestions.isEmpty
                                    ? Text(
                                        'Aramana uygun malzeme bulunamadı.',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium,
                                      )
                                    : Container(
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: AppColors.white,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          border: Border.all(
                                            color: AppColors.borderLight,
                                          ),
                                        ),
                                        child: Column(
                                          children: searchSuggestions
                                              .take(6)
                                              .map((String ingredient) {
                                                return ListTile(
                                                  dense: true,
                                                  title: Text(
                                                    titleCaseTr(ingredient),
                                                  ),
                                                  trailing: const Icon(
                                                    Icons.add_circle_rounded,
                                                    color:
                                                        AppColors.greenPrimary,
                                                  ),
                                                  onTap: () =>
                                                      _selectFromSearch(
                                                        ingredient,
                                                      ),
                                                );
                                              })
                                              .toList(),
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x2),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.x2),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Önerilen Malzemeler',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppSpacing.x1),
                              Wrap(
                                spacing: AppSpacing.x1,
                                runSpacing: AppSpacing.x1,
                                children: visibleList.map((String ingredient) {
                                  final bool isSelected = _selected.contains(
                                    ingredient,
                                  );
                                  return FilterChip(
                                    label: Text(titleCaseTr(ingredient)),
                                    selected: isSelected,
                                    checkmarkColor: AppColors.greenPrimary,
                                    onSelected: (bool value) =>
                                        _toggleIngredient(ingredient, value),
                                  );
                                }).toList(),
                              ),
                              if (_freshlyRevealed.isNotEmpty) ...<Widget>[
                                const SizedBox(height: AppSpacing.x2),
                                Text(
                                  'Sana benzer yeni öneriler',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.labelMedium,
                                ),
                                const SizedBox(height: AppSpacing.x1),
                                Wrap(
                                  spacing: AppSpacing.x1,
                                  runSpacing: AppSpacing.x1,
                                  children: (_freshlyRevealed.toList()..sort())
                                      .map(
                                        (String ingredient) => Chip(
                                          avatar: const Icon(
                                            Icons.auto_awesome_rounded,
                                            size: 16,
                                            color: AppColors.orangeSecondary,
                                          ),
                                          label: Text(titleCaseTr(ingredient)),
                                          backgroundColor:
                                              AppColors.orangeSurface,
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
                      Text(
                        'Seçilen Malzemeler',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.x1),
                      if (_selected.isEmpty)
                        Text(
                          'Henüz malzeme seçmedin.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        )
                      else
                        Wrap(
                          spacing: AppSpacing.x1,
                          runSpacing: AppSpacing.x1,
                          children: (_selected.toList()..sort())
                              .map(
                                (String ingredient) => Chip(
                                  avatar: const Icon(
                                    Icons.check_circle_rounded,
                                    size: 16,
                                    color: AppColors.greenPrimary,
                                  ),
                                  label: Text(titleCaseTr(ingredient)),
                                ),
                              )
                              .toList(),
                        ),
                      const SizedBox(height: AppSpacing.x3),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _selected.isEmpty
                              ? null
                              : () => widget.onCompleted(
                                  Set<String>.from(_selected),
                                ),
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('Devam Et'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
