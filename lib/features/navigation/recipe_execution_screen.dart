import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/models/recipe.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/step_animations.dart';

class RecipeExecutionScreen extends StatefulWidget {
  const RecipeExecutionScreen({super.key, required this.recipe});

  final Recipe recipe;

  @override
  State<RecipeExecutionScreen> createState() => _RecipeExecutionScreenState();
}

class _RecipeExecutionScreenState extends State<RecipeExecutionScreen> {
  int _currentStepIndex = 0;
  Timer? _timer;
  int _remainingSeconds = 0;
  bool _timerActive = false;

  @override
  void initState() {
    super.initState();
    _initCurrentStep();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _initCurrentStep() {
    _timer?.cancel();

    if (_currentStepIndex == widget.recipe.steps.length) {
      // Final Serve Step
      setState(() {
        _remainingSeconds = 0;
        _timerActive = false;
      });
      return;
    }

    final RecipeStep currentStep = widget.recipe.steps[_currentStepIndex];
    if (currentStep.durationInSeconds != null &&
        currentStep.durationInSeconds! > 0) {
      setState(() {
        _remainingSeconds = currentStep.durationInSeconds!;
        _timerActive = true;
      });
      _startTimer();
    } else {
      setState(() {
        _remainingSeconds = 0;
        _timerActive = false;
      });
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
        if (_remainingSeconds == 0) {
          timer.cancel();
          setState(() {
            _timerActive = false;
          });
          _playTimerDoneSound();
        }
      }
    });
  }

  Future<void> _playTimerDoneSound() async {
    for (int i = 0; i < 3; i++) {
      SystemSound.play(SystemSoundType.alert);
      HapticFeedback.heavyImpact();
      await Future<void>.delayed(const Duration(milliseconds: 400));
    }
  }

  void _nextStep() {
    if (_currentStepIndex < widget.recipe.steps.length) {
      setState(() {
        _currentStepIndex++;
      });
      _initCurrentStep();
    } else {
      // Finished everything including the serve screen
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tebrikler! Tarifi tamamladınız.')),
      );
    }
  }

  String _formatTime(int seconds) {
    final int minutes = seconds ~/ 60;
    final int remainingSeconds = seconds % 60;
    final String mStr = minutes.toString().padLeft(2, '0');
    final String sStr = remainingSeconds.toString().padLeft(2, '0');
    return '$mStr:$sStr';
  }

  @override
  Widget build(BuildContext context) {
    final bool isServeStep = _currentStepIndex == widget.recipe.steps.length;
    final RecipeStep? currentStep = isServeStep
        ? null
        : widget.recipe.steps[_currentStepIndex];
    final bool canProceed = !_timerActive || _remainingSeconds == 0;

    return Scaffold(
      backgroundColor: AppColors.greenPrimary, // Dark green background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          isServeStep
              ? 'Afiyet Olsun!'
              : 'Adım ${_currentStepIndex + 1} / ${widget.recipe.steps.length}',
          style: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.x3),
          child: Column(
            children: <Widget>[
              const Spacer(flex: 1),

              // Animated White GIF-like Icon
              StepAnimatedIcon(
                actionType: isServeStep ? 'serve' : currentStep!.actionType,
                size: 160,
              ),

              const Spacer(flex: 1),

              // Description
              Text(
                isServeStep
                    ? 'Tarif tamamlandı, servise hazır! Ellerinize sağlık.'
                    : currentStep!.description,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.white,
                  height: 1.4,
                ),
              ),

              const Spacer(flex: 2),

              // Timer if applicable
              if (!isServeStep &&
                  currentStep!.durationInSeconds != null &&
                  currentStep.durationInSeconds! > 0)
                Column(
                  children: <Widget>[
                    Text(
                      _formatTime(_remainingSeconds),
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 64,
                        fontWeight: FontWeight.w800,
                        fontFeatures: <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x1),
                    Text(
                      _remainingSeconds > 0 ? 'Kalan Süre' : 'Süre Doldu!',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),

              const Spacer(flex: 2),

              // Buttons
              Column(
                children: <Widget>[
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: canProceed ? _nextStep : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.white,
                        foregroundColor: AppColors.greenPrimary,
                        disabledBackgroundColor: AppColors.white.withValues(
                          alpha: 0.3,
                        ),
                        disabledForegroundColor: AppColors.white.withValues(
                          alpha: 0.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        isServeStep ? 'Bitir' : 'Tamamlandı',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  // Skip anyway button
                  if (_timerActive && _remainingSeconds > 0)
                    TextButton(
                      onPressed: _nextStep,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.white.withValues(alpha: 0.6),
                      ),
                      child: const Text(
                        'Yine de geç',
                        style: TextStyle(decoration: TextDecoration.underline),
                      ),
                    )
                  else
                    const SizedBox(
                      height: 48,
                    ), // Placeholder for spacing consistency
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
