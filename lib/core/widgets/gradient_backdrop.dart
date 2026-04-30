import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class GradientBackdrop extends StatelessWidget {
  const GradientBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[AppColors.white, AppColors.cream],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        Positioned(
          top: -80,
          right: -40,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.greenSurface.withValues(alpha: 0.55),
            ),
          ),
        ),
        Positioned(
          bottom: -90,
          left: -20,
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.orangeSurface.withValues(alpha: 0.45),
            ),
          ),
        ),
      ],
    );
  }
}
