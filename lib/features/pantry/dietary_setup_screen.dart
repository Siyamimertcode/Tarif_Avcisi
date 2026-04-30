import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_backdrop.dart';

class DietarySetupScreen extends StatefulWidget {
  const DietarySetupScreen({super.key, required this.onCompleted});

  final void Function(List<String> habits, List<String> allergies) onCompleted;

  @override
  State<DietarySetupScreen> createState() => _DietarySetupScreenState();
}

class _DietarySetupScreenState extends State<DietarySetupScreen>
    with SingleTickerProviderStateMixin {
  static const List<_DietaryOption> _dietaryOptions = <_DietaryOption>[
    _DietaryOption(label: 'Vejetaryen', icon: Icons.eco_rounded),
    _DietaryOption(label: 'Vegan', icon: Icons.spa_rounded),
    _DietaryOption(label: 'Glutensiz', icon: Icons.no_meals_rounded),
    _DietaryOption(label: 'Laktozsuz', icon: Icons.water_drop_rounded),
  ];

  final Set<String> _selectedHabits = <String>{};
  bool _noRestriction = false;

  final TextEditingController _allergyController = TextEditingController();
  final FocusNode _allergyFocus = FocusNode();
  final List<String> _allergies = <String>[];
  bool _noAllergy = false;

  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _allergyController.dispose();
    _allergyFocus.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _toggleHabit(String habit) {
    setState(() {
      _noRestriction = false;
      if (_selectedHabits.contains(habit)) {
        _selectedHabits.remove(habit);
      } else {
        _selectedHabits.add(habit);
      }
    });
  }

  void _selectNoRestriction() {
    setState(() {
      _noRestriction = !_noRestriction;
      if (_noRestriction) _selectedHabits.clear();
    });
  }

  void _addAllergy() {
    final String text = _allergyController.text.trim();
    if (text.isEmpty) return;
    final String normalized =
        text[0].toUpperCase() + text.substring(1).toLowerCase();
    if (!_allergies.contains(normalized)) {
      setState(() {
        _allergies.add(normalized);
        _noAllergy = false;
      });
    }
    _allergyController.clear();
    _allergyFocus.requestFocus();
  }

  void _removeAllergy(String a) => setState(() => _allergies.remove(a));

  void _complete() {
    final List<String> habits =
        _noRestriction ? <String>[] : _selectedHabits.toList();
    final List<String> allergies =
        _noAllergy ? <String>[] : List<String>.from(_allergies);
    widget.onCompleted(habits, allergies);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Beslenme Profilin')),
      body: Stack(
        children: <Widget>[
          const GradientBackdrop(),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.x3,
                  vertical: AppSpacing.x2,
                ),
                children: <Widget>[
                  // ── Header ─────────────────────────────────────
                  Text(
                    'Sana özel tarifler için\nbeslenme profilini oluştur',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'İsteğe bağlı · Profilinden istediğin zaman güncelleyebilirsin.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.x3),

                  // ── Yeme Alışkanlıkları ─────────────────────────
                  _SectionCard(
                    icon: Icons.restaurant_menu_rounded,
                    iconColor: AppColors.orangeSecondary,
                    title: 'Yeme Alışkanlıkları',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        // Herhangi bir kısıtlamam yok — PROMINENT
                        _PrimaryToggle(
                          selected: _noRestriction,
                          label: 'Herhangi bir kısıtlamam yok',
                          icon: Icons.thumb_up_rounded,
                          color: AppColors.greenPrimary,
                          onTap: _selectNoRestriction,
                        ),
                        const SizedBox(height: 12),
                        // 2×2 grid
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 2.6,
                          children: _dietaryOptions.map((opt) {
                            final bool sel =
                                !_noRestriction &&
                                _selectedHabits.contains(opt.label);
                            return _DietChip(
                              option: opt,
                              selected: sel,
                              onTap: () => _toggleHabit(opt.label),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x2),

                  // ── Alerjiler ────────────────────────────────────
                  _SectionCard(
                    icon: Icons.health_and_safety_rounded,
                    iconColor: Colors.red.shade500,
                    title: 'Alerjiler & Hassasiyetler',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        // Hiçbir alerjim yok — PROMINENT
                        _PrimaryToggle(
                          selected: _noAllergy,
                          label: 'Hiçbir gıdaya alerjim yok',
                          icon: Icons.verified_rounded,
                          color: Colors.green.shade600,
                          onTap: () {
                            setState(() {
                              _noAllergy = !_noAllergy;
                              if (_noAllergy) _allergies.clear();
                            });
                          },
                        ),
                        if (!_noAllergy) ...<Widget>[
                          const SizedBox(height: 12),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: TextField(
                                  controller: _allergyController,
                                  focusNode: _allergyFocus,
                                  textInputAction: TextInputAction.done,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  decoration: InputDecoration(
                                    hintText:
                                        'Örn: Fıstık, Süt, Gluten...',
                                    prefixIcon: Icon(
                                      Icons.warning_amber_rounded,
                                      color: Colors.red.shade400,
                                      size: 20,
                                    ),
                                    suffixIcon:
                                        _allergyController.text.isEmpty
                                            ? null
                                            : IconButton(
                                                icon: const Icon(
                                                    Icons.close_rounded,
                                                    size: 18),
                                                onPressed: () => setState(
                                                    () => _allergyController
                                                        .clear()),
                                              ),
                                  ),
                                  onChanged: (_) => setState(() {}),
                                  onSubmitted: (_) => _addAllergy(),
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton(
                                onPressed: _allergyController.text
                                        .trim()
                                        .isEmpty
                                    ? null
                                    : _addAllergy,
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.red.shade500,
                                  minimumSize: const Size(52, 52),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Icon(Icons.add_rounded),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (_allergies.isEmpty)
                            Text(
                              'Alerjik olduğun gıdaları yukarıdan ekleyebilirsin.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AppColors.textSecondary),
                            )
                          else
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _allergies.map((String a) {
                                return Chip(
                                  avatar: Icon(
                                    Icons.warning_amber_rounded,
                                    size: 14,
                                    color: Colors.red.shade600,
                                  ),
                                  label: Text(a),
                                  backgroundColor: Colors.red.shade50,
                                  side:
                                      BorderSide(color: Colors.red.shade200),
                                  deleteIcon: Icon(Icons.close_rounded,
                                      size: 14,
                                      color: Colors.red.shade600),
                                  onDeleted: () => _removeAllergy(a),
                                );
                              }).toList(),
                            ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x4),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _complete,
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: const Text('Kurulumu Tamamla'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x2),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Prominent "none" toggle ────────────────────────────────────────────────
class _PrimaryToggle extends StatelessWidget {
  const _PrimaryToggle({
    required this.selected,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final bool selected;
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: selected ? color : color.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? color : color.withValues(alpha: 0.30),
            width: selected ? 1.5 : 1,
          ),
          boxShadow: selected
              ? <BoxShadow>[
                  BoxShadow(
                    color: color.withValues(alpha: 0.22),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: <Widget>[
            Icon(
              selected ? icon : icon,
              color: selected ? Colors.white : color,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : color,
                    ),
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle_rounded,
                  color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }
}

// ── 2×2 diet chip ────────────────────────────────────────────────────────
class _DietChip extends StatelessWidget {
  const _DietChip({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _DietaryOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color base = AppColors.orangeSecondary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? base : base.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? base : base.withValues(alpha: 0.30),
            width: selected ? 1.5 : 1,
          ),
          boxShadow: selected
              ? <BoxShadow>[
                  BoxShadow(
                    color: base.withValues(alpha: 0.20),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              option.icon,
              size: 16,
              color: selected ? Colors.white : base,
            ),
            const SizedBox(width: 7),
            Text(
              option.label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : base,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DietaryOption {
  const _DietaryOption({required this.label, required this.icon});
  final String label;
  final IconData icon;
}

// ── Section card ──────────────────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.x2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.x2),
            child,
          ],
        ),
      ),
    );
  }
}
