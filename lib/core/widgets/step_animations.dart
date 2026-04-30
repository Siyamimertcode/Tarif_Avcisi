import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class StepAnimatedIcon extends StatefulWidget {
  const StepAnimatedIcon({
    super.key,
    required this.actionType,
    this.size = 140,
  });

  final String actionType;
  final double size;

  @override
  State<StepAnimatedIcon> createState() => _StepAnimatedIconState();
}

class _StepAnimatedIconState extends State<StepAnimatedIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _RecipeAnimationsPainter(
            actionType: widget.actionType,
            value: _controller.value,
          ),
        );
      },
    );
  }
}

class _RecipeAnimationsPainter extends CustomPainter {
  _RecipeAnimationsPainter({
    required this.actionType,
    required this.value,
  });

  final String actionType;
  final double value; // 0.0 to 1.0

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = AppColors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.05
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Paint fillPaint = Paint()
      ..color = AppColors.white
      ..style = PaintingStyle.fill;

    switch (actionType) {
      case 'chop':
        _drawChop(canvas, size, paint, fillPaint);
        break;
      case 'mix':
        _drawMix(canvas, size, paint, fillPaint);
        break;
      case 'pour':
      case 'add':
        _drawPour(canvas, size, paint, fillPaint);
        break;
      case 'cook':
      case 'boil':
        _drawCook(canvas, size, paint, fillPaint);
        break;
      case 'fry':
        _drawFry(canvas, size, paint, fillPaint);
        break;
      case 'bake':
        _drawBake(canvas, size, paint, fillPaint);
        break;
      case 'rest':
        _drawRest(canvas, size, paint, fillPaint);
        break;
      case 'serve':
        _drawServe(canvas, size, paint, fillPaint);
        break;
      case 'oil':
        _drawOil(canvas, size, paint, fillPaint);
        break;
      case 'sprinkle':
        _drawSprinkle(canvas, size, paint, fillPaint);
        break;
      case 'melt':
        _drawMelt(canvas, size, paint, fillPaint);
        break;
      case 'squeeze':
        _drawSqueeze(canvas, size, paint, fillPaint);
        break;
      case 'strain':
        _drawStrain(canvas, size, paint, fillPaint);
        break;
      case 'arrange':
        _drawArrange(canvas, size, paint, fillPaint);
        break;
      case 'whisk':
        _drawWhisk(canvas, size, paint, fillPaint);
        break;
      case 'grate':
        _drawGrate(canvas, size, paint, fillPaint);
        break;
      case 'crack_egg':
        _drawCrackEgg(canvas, size, paint, fillPaint);
        break;
      default:
        _drawGeneral(canvas, size, paint, fillPaint);
        break;
    }
  }

  void _drawChop(Canvas canvas, Size size, Paint paint, Paint fillPaint) {
    // Cutting board
    final Rect boardRect = Rect.fromLTWH(
        size.width * 0.1, size.height * 0.75, size.width * 0.8, size.height * 0.1);
    canvas.drawRRect(RRect.fromRectAndRadius(boardRect, const Radius.circular(8)), paint);

    // Food (moving slightly left to simulate being chopped)
    final double foodProgress = value;
    canvas.drawArc(
      Rect.fromLTWH(size.width * 0.3 - (foodProgress * 5), size.height * 0.65, size.width * 0.4, size.height * 0.1),
      math.pi,
      math.pi,
      true,
      fillPaint,
    );

    // Chopped pieces
    if (value > 0.3) {
      canvas.drawRect(Rect.fromLTWH(size.width * 0.7, size.height * 0.68, size.width * 0.05, size.height * 0.07), fillPaint);
    }
    if (value > 0.6) {
      canvas.drawRect(Rect.fromLTWH(size.width * 0.78, size.height * 0.68, size.width * 0.05, size.height * 0.07), fillPaint);
    }

    // Knife (moves up and down, and slightly right to left)
    // Use a quick chop motion: math.sin with high frequency or power
    final double chopCycle = (value * 3) % 1.0; 
    // 0 to 0.5 goes down, 0.5 to 1.0 goes up
    final double knifeY = math.sin(chopCycle * math.pi) * (size.height * 0.2);
    
    canvas.save();
    canvas.translate(size.width * 0.6, size.height * 0.55 - knifeY);
    // Draw knife blade
    final Path knife = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.3, size.height * 0.1)
      ..lineTo(size.width * 0.3, size.height * 0.2)
      ..lineTo(0, size.height * 0.1)
      ..close();
    canvas.drawPath(knife, fillPaint);
    
    // Draw handle
    final Path handle = Path()
      ..moveTo(size.width * 0.3, size.height * 0.12)
      ..lineTo(size.width * 0.45, size.height * 0.16)
      ..lineTo(size.width * 0.42, size.height * 0.22)
      ..lineTo(size.width * 0.3, size.height * 0.18)
      ..close();
    canvas.drawPath(handle, fillPaint);
    canvas.restore();
  }

  void _drawMix(Canvas canvas, Size size, Paint paint, Paint fillPaint) {
    // Bowl
    final Rect bowlRect = Rect.fromLTWH(size.width * 0.1, size.height * 0.4, size.width * 0.8, size.height * 0.5);
    canvas.drawArc(bowlRect, 0, math.pi, false, paint);
    canvas.drawLine(Offset(size.width * 0.1, size.height * 0.65), Offset(size.width * 0.9, size.height * 0.65), paint);

    // Spoon stirring
    canvas.save();
    // Stirring circular motion
    final double cx = size.width * 0.5;
    final double cy = size.height * 0.5;
    final double angle = value * math.pi * 2;
    
    // Spoon top moves in a circle, bottom stays mostly in center
    final double spoonTopX = cx + math.cos(angle) * (size.width * 0.2);
    final double spoonTopY = cy * 0.4 + math.sin(angle) * (size.height * 0.05);
    
    final double spoonBotX = cx + math.cos(angle + math.pi) * (size.width * 0.15);
    final double spoonBotY = cy * 1.3;

    canvas.drawLine(Offset(spoonTopX, spoonTopY), Offset(spoonBotX, spoonBotY), paint..strokeWidth = size.width * 0.06);
    
    // Spoon head
    canvas.drawCircle(Offset(spoonBotX, spoonBotY), size.width * 0.08, fillPaint);
    
    canvas.restore();
  }

  void _drawPour(Canvas canvas, Size size, Paint paint, Paint fillPaint) {
    // Bottom Bowl
    final Rect bowlRect = Rect.fromLTWH(size.width * 0.3, size.height * 0.6, size.width * 0.6, size.height * 0.4);
    canvas.drawArc(bowlRect, 0, math.pi, false, paint);
    canvas.drawLine(Offset(size.width * 0.3, size.height * 0.8), Offset(size.width * 0.9, size.height * 0.8), paint);

    // Top Pitcher (tilted)
    canvas.save();
    canvas.translate(size.width * 0.3, size.height * 0.3);
    canvas.rotate(-math.pi / 4); // tilted 45 degrees
    
    final Rect pitcherRect = Rect.fromLTWH(-size.width * 0.15, -size.height * 0.2, size.width * 0.3, size.height * 0.4);
    canvas.drawRect(pitcherRect, paint);
    // Spout
    canvas.drawLine(Offset(-size.width * 0.15, -size.height * 0.2), Offset(-size.width * 0.25, -size.height * 0.1), paint);
    canvas.drawLine(Offset(-size.width * 0.25, -size.height * 0.1), Offset(-size.width * 0.15, 0), paint);
    canvas.restore();

    // Dropping line / stream
    final Path stream = Path()
      ..moveTo(size.width * 0.4, size.height * 0.4)
      ..lineTo(size.width * 0.4, size.height * 0.7);
    canvas.drawPath(stream, paint..strokeWidth = size.width * 0.02);
    
    final double dropY1 = size.height * 0.5 + (value * size.height * 0.3);
    final double dropY2 = size.height * 0.5 + (((value + 0.5) % 1.0) * size.height * 0.3);
    
    canvas.drawCircle(Offset(size.width * 0.4, dropY1), size.width * 0.03, fillPaint);
    canvas.drawCircle(Offset(size.width * 0.45, dropY2), size.width * 0.02, fillPaint);
  }

  void _drawCook(Canvas canvas, Size size, Paint paint, Paint fillPaint) {
    // Fire / Stove
    final double flicker = math.sin(value * math.pi * 6) * 0.1;
    for (int i = 0; i < 3; i++) {
      final double dx = size.width * 0.35 + (i * size.width * 0.15);
      final double dy = size.height * 0.85;
      final double flameHeight = size.height * 0.15 * (1.0 + (i == 1 ? flicker : -flicker));
      
      final Path flame = Path()
        ..moveTo(dx, dy)
        ..quadraticBezierTo(dx - size.width * 0.05, dy - flameHeight * 0.5, dx, dy - flameHeight)
        ..quadraticBezierTo(dx + size.width * 0.05, dy - flameHeight * 0.5, dx, dy);
      canvas.drawPath(flame, fillPaint);
    }

    // Pot
    final Rect potRect = Rect.fromLTWH(size.width * 0.2, size.height * 0.4, size.width * 0.6, size.height * 0.4);
    canvas.drawRRect(RRect.fromRectAndRadius(potRect, const Radius.circular(12)), paint);
    
    // Pot handles
    canvas.drawLine(Offset(size.width * 0.1, size.height * 0.5), Offset(size.width * 0.2, size.height * 0.5), paint);
    canvas.drawLine(Offset(size.width * 0.8, size.height * 0.5), Offset(size.width * 0.9, size.height * 0.5), paint);

    // Steam
    final double steamY = value * size.height * 0.3;
    final Paint steamPaint = Paint()
      ..color = AppColors.white.withValues(alpha: 1.0 - value)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.04
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 2; i++) {
      final double sx = size.width * 0.4 + (i * size.width * 0.2);
      final double sy = size.height * 0.3 - steamY;
      final Path sPath = Path()
        ..moveTo(sx, sy)
        ..quadraticBezierTo(sx - size.width * 0.05, sy - size.height * 0.05, sx, sy - size.height * 0.1)
        ..quadraticBezierTo(sx + size.width * 0.05, sy - size.height * 0.15, sx, sy - size.height * 0.2);
      canvas.drawPath(sPath, steamPaint);
    }
  }

  void _drawFry(Canvas canvas, Size size, Paint paint, Paint fillPaint) {
    // Pan shaking left and right
    final double shake = math.sin(value * math.pi * 8) * (size.width * 0.05);
    
    canvas.save();
    canvas.translate(shake, 0);
    
    // Fire below pan
    final double flicker = math.sin(value * math.pi * 6) * 0.1;
    for (int i = 0; i < 3; i++) {
      final double dx = size.width * 0.35 + (i * size.width * 0.15);
      final double dy = size.height * 0.85;
      final double flameHeight = size.height * 0.12 * (1.0 + (i == 1 ? flicker : -flicker));
      
      final Path flame = Path()
        ..moveTo(dx, dy)
        ..quadraticBezierTo(dx - size.width * 0.05, dy - flameHeight * 0.5, dx, dy - flameHeight)
        ..quadraticBezierTo(dx + size.width * 0.05, dy - flameHeight * 0.5, dx, dy);
      canvas.drawPath(flame, fillPaint);
    }

    // Frying Pan
    final Rect panRect = Rect.fromLTWH(size.width * 0.2, size.height * 0.6, size.width * 0.6, size.height * 0.15);
    canvas.drawArc(panRect, 0, math.pi, false, paint);
    canvas.drawLine(Offset(size.width * 0.2, size.height * 0.675), Offset(size.width * 0.8, size.height * 0.675), paint);
    
    // Pan Handle
    canvas.drawLine(Offset(size.width * 0.8, size.height * 0.675), Offset(size.width * 0.95, size.height * 0.5), paint..strokeWidth = size.width * 0.04);
    
    // Food tossing in pan
    final double toss = math.sin(value * math.pi) * (size.height * 0.1);
    canvas.drawCircle(Offset(size.width * 0.4, size.height * 0.6 - toss), size.width * 0.04, fillPaint);
    canvas.drawCircle(Offset(size.width * 0.6, size.height * 0.55 - (toss * 0.8)), size.width * 0.03, fillPaint);
    
    canvas.restore();
  }

  void _drawBake(Canvas canvas, Size size, Paint paint, Paint fillPaint) {
    // Oven Outline
    final Rect ovenRect = Rect.fromLTWH(size.width * 0.15, size.height * 0.2, size.width * 0.7, size.height * 0.6);
    canvas.drawRRect(RRect.fromRectAndRadius(ovenRect, const Radius.circular(16)), paint);

    // Oven Window
    final Rect windowRect = Rect.fromLTWH(size.width * 0.25, size.height * 0.4, size.width * 0.5, size.height * 0.3);
    canvas.drawRRect(RRect.fromRectAndRadius(windowRect, const Radius.circular(8)), paint);

    // Oven Knobs
    canvas.drawCircle(Offset(size.width * 0.3, size.height * 0.3), size.width * 0.03, fillPaint);
    canvas.drawCircle(Offset(size.width * 0.45, size.height * 0.3), size.width * 0.03, fillPaint);
    canvas.drawCircle(Offset(size.width * 0.7, size.height * 0.3), size.width * 0.03, fillPaint);

    // Glowing heat inside
    final double pulse = (math.sin(value * math.pi * 2) + 1.0) / 2.0; // 0.0 to 1.0
    final Paint glowPaint = Paint()
      ..color = AppColors.white.withValues(alpha: 0.3 + (pulse * 0.5))
      ..style = PaintingStyle.fill;
    
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.3, size.height * 0.45, size.width * 0.4, size.height * 0.2), const Radius.circular(4)), glowPaint);
  }

  void _drawRest(Canvas canvas, Size size, Paint paint, Paint fillPaint) {
    // Hourglass
    final double flipAngle = value > 0.8 ? (value - 0.8) * 5 * math.pi : 0.0; 
    
    canvas.save();
    canvas.translate(size.width * 0.5, size.height * 0.5);
    canvas.rotate(flipAngle);

    final Path glass = Path()
      ..moveTo(-size.width * 0.2, -size.height * 0.3)
      ..lineTo(size.width * 0.2, -size.height * 0.3)
      ..lineTo(size.width * 0.05, 0)
      ..lineTo(size.width * 0.2, size.height * 0.3)
      ..lineTo(-size.width * 0.2, size.height * 0.3)
      ..lineTo(-size.width * 0.05, 0)
      ..close();
    
    canvas.drawPath(glass, paint);

    // Sand dropping
    if (value <= 0.8) {
      final double sandProgress = value / 0.8;
      // Top sand
      final Path topSand = Path()
        ..moveTo(-size.width * 0.2 + (sandProgress * size.width * 0.15), -size.height * 0.3 + (sandProgress * size.height * 0.3))
        ..lineTo(size.width * 0.2 - (sandProgress * size.width * 0.15), -size.height * 0.3 + (sandProgress * size.height * 0.3))
        ..lineTo(0, 0)
        ..close();
      canvas.drawPath(topSand, fillPaint);

      // Bottom sand pile
      final Path botSand = Path()
        ..moveTo(-size.width * 0.2, size.height * 0.3)
        ..lineTo(size.width * 0.2, size.height * 0.3)
        ..lineTo(0, size.height * 0.3 - (sandProgress * size.height * 0.25))
        ..close();
      canvas.drawPath(botSand, fillPaint);

      // Dropping line
      canvas.drawLine(const Offset(0, 0), Offset(0, size.height * 0.3), paint..strokeWidth = size.width * 0.02);
    }
    canvas.restore();
  }

  void _drawServe(Canvas canvas, Size size, Paint paint, Paint fillPaint) {
    // Fork and Knife sliding in slightly and a Plate in the center
    final double slide = (1.0 - value) * (size.width * 0.05); // slight breathing motion
    
    // Plate
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.5), size.width * 0.3, paint);
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.5), size.width * 0.2, paint..strokeWidth = size.width * 0.02);

    // Fork (Left)
    canvas.save();
    canvas.translate(-slide - size.width * 0.05, 0); // moved slightly left
    final Path fork = Path()
      ..moveTo(size.width * 0.1, size.height * 0.25)
      ..lineTo(size.width * 0.1, size.height * 0.4)
      ..quadraticBezierTo(size.width * 0.1, size.height * 0.5, size.width * 0.15, size.height * 0.5)
      ..lineTo(size.width * 0.15, size.height * 0.8)
      ..moveTo(size.width * 0.15, size.height * 0.25)
      ..lineTo(size.width * 0.15, size.height * 0.5)
      ..moveTo(size.width * 0.2, size.height * 0.25)
      ..lineTo(size.width * 0.2, size.height * 0.4)
      ..quadraticBezierTo(size.width * 0.2, size.height * 0.5, size.width * 0.15, size.height * 0.5);
    canvas.drawPath(fork, paint..strokeWidth = size.width * 0.03);
    canvas.restore();

    // Knife (Right)
    canvas.save();
    canvas.translate(slide + size.width * 0.05, 0); // moved slightly right
    
    // Blade
    final Path knifeBlade = Path()
      ..moveTo(size.width * 0.86, size.height * 0.5) // bottom right of blade
      ..lineTo(size.width * 0.86, size.height * 0.25) // straight spine to top tip
      ..quadraticBezierTo(size.width * 0.78, size.height * 0.25, size.width * 0.78, size.height * 0.4) // sharp edge curving left
      ..lineTo(size.width * 0.82, size.height * 0.5) // back to base
      ..close();
    canvas.drawPath(knifeBlade, fillPaint);
    
    // Handle
    final Rect handleRect = Rect.fromLTWH(size.width * 0.82, size.height * 0.5, size.width * 0.04, size.height * 0.3);
    canvas.drawRRect(RRect.fromRectAndRadius(handleRect, const Radius.circular(4)), paint..style = PaintingStyle.fill);
    
    canvas.restore();
  }

  void _drawOil(Canvas canvas, Size size, Paint paint, Paint fillPaint) {
    // Pan
    final Rect panRect = Rect.fromLTWH(size.width * 0.2, size.height * 0.7, size.width * 0.6, size.height * 0.1);
    canvas.drawArc(panRect, 0, math.pi, false, paint);
    canvas.drawLine(Offset(size.width * 0.2, size.height * 0.75), Offset(size.width * 0.8, size.height * 0.75), paint);
    
    // Brush moving back and forth
    final double brushX = math.sin(value * math.pi * 2) * (size.width * 0.2);
    
    canvas.save();
    canvas.translate(size.width * 0.5 + brushX, size.height * 0.65);
    
    // Brush handle
    canvas.drawLine(Offset(0, -size.height * 0.3), Offset(0, -size.height * 0.1), paint..strokeWidth = size.width * 0.06);
    // Brush bristles
    final Rect bristleRect = Rect.fromLTWH(-size.width * 0.08, -size.height * 0.1, size.width * 0.16, size.height * 0.1);
    canvas.drawRect(bristleRect, paint..strokeWidth = size.width * 0.02);
    // Draw lines inside bristle
    canvas.drawLine(Offset(-size.width * 0.04, -size.height * 0.1), Offset(-size.width * 0.04, 0), paint..strokeWidth = size.width * 0.01);
    canvas.drawLine(Offset(size.width * 0.04, -size.height * 0.1), Offset(size.width * 0.04, 0), paint..strokeWidth = size.width * 0.01);
    
    canvas.restore();
  }

  void _drawSprinkle(Canvas canvas, Size size, Paint paint, Paint fillPaint) {
    // Shaker tilting left and right
    final double tilt = math.sin(value * math.pi * 4) * 0.3; // radians, slightly less tilt
    
    canvas.save();
    canvas.translate(size.width * 0.5, size.height * 0.25); // higher
    canvas.rotate(tilt + math.pi); // rotate upside down
    
    // Shaker Body
    final Rect shakerRect = Rect.fromLTWH(-size.width * 0.15, -size.height * 0.2, size.width * 0.3, size.height * 0.3);
    canvas.drawRRect(RRect.fromRectAndRadius(shakerRect, const Radius.circular(8)), paint);
    // Shaker Top
    canvas.drawArc(Rect.fromLTWH(-size.width * 0.15, -size.height * 0.25, size.width * 0.3, size.height * 0.1), math.pi, math.pi, false, paint);
    
    // Dots inside top
    canvas.drawCircle(Offset(-size.width * 0.05, -size.height * 0.22), size.width * 0.01, fillPaint);
    canvas.drawCircle(Offset(size.width * 0.05, -size.height * 0.22), size.width * 0.01, fillPaint);
    
    canvas.restore();
    
    // Falling sprinkles with more randomness
    for (int i = 0; i < 15; i++) { // More sprinkles
      final double fallProgress = (value + (i * 0.066)) % 1.0;
      final double randomSpread = math.sin(i * 12.34) * size.width * 0.2;
      final double floatOffset = math.cos(value * math.pi * 2 + i) * size.width * 0.05;
      final double dx = size.width * 0.5 + randomSpread + floatOffset;
      final double dy = size.height * 0.45 + (fallProgress * size.height * 0.55);
      final double radius = size.width * (0.01 + (i % 3) * 0.005);
      canvas.drawCircle(Offset(dx, dy), radius, fillPaint..color = AppColors.white.withValues(alpha: 1.0 - fallProgress));
    }
  }

  void _drawMelt(Canvas canvas, Size size, Paint paint, Paint fillPaint) {
    // Bottom pot (Boiling water)
    final Rect potRect = Rect.fromLTWH(size.width * 0.2, size.height * 0.5, size.width * 0.6, size.height * 0.4);
    canvas.drawRRect(RRect.fromRectAndRadius(potRect, const Radius.circular(8)), paint);
    
    // Flames
    final double flicker = math.sin(value * math.pi * 6) * 0.1;
    final Path flame = Path()
      ..moveTo(size.width * 0.5, size.height * 0.95)
      ..quadraticBezierTo(size.width * 0.4, size.height * 0.85 - flicker * 10, size.width * 0.5, size.height * 0.8 - flicker * 10)
      ..quadraticBezierTo(size.width * 0.6, size.height * 0.85 + flicker * 10, size.width * 0.5, size.height * 0.95);
    canvas.drawPath(flame, fillPaint);

    // Top Bowl (Benmari)
    final Rect bowlRect = Rect.fromLTWH(size.width * 0.15, size.height * 0.3, size.width * 0.7, size.height * 0.3);
    canvas.drawArc(bowlRect, 0, math.pi, false, paint);
    canvas.drawLine(Offset(size.width * 0.15, size.height * 0.45), Offset(size.width * 0.85, size.height * 0.45), paint);

    // Chocolate block melting
    final double meltProgress = (math.sin(value * math.pi * 2) + 1.0) / 2.0; // 0 to 1
    final double blockHeight = size.height * 0.15 * (1.0 - meltProgress * 0.7);
    final double blockWidth = size.width * 0.2 + (meltProgress * size.width * 0.2);
    final double blockY = size.height * 0.45 - blockHeight;

    final Rect chocRect = Rect.fromLTWH(size.width * 0.5 - blockWidth / 2, blockY, blockWidth, blockHeight);
    canvas.drawRRect(RRect.fromRectAndRadius(chocRect, Radius.circular(4 + meltProgress * 8)), fillPaint);
    
    // Steam from bottom pot
    final double steamY = (value * size.height * 0.2) % (size.height * 0.2);
    canvas.drawLine(Offset(size.width * 0.25, size.height * 0.45 - steamY), Offset(size.width * 0.25, size.height * 0.4 - steamY), paint..strokeWidth = size.width * 0.02);
    canvas.drawLine(Offset(size.width * 0.75, size.height * 0.45 - steamY), Offset(size.width * 0.75, size.height * 0.4 - steamY), paint..strokeWidth = size.width * 0.02);
  }

  void _drawSqueeze(Canvas canvas, Size size, Paint paint, Paint fillPaint) {
    // Hand / Squeezing motion on a lemon half
    final double squeeze = math.sin(value * math.pi * 2) * 0.5 + 0.5; // 0 to 1
    
    // Lemon Half
    final double lemonWidth = size.width * 0.4 + (squeeze * size.width * 0.1);
    final double lemonHeight = size.height * 0.25 - (squeeze * size.height * 0.05);
    
    canvas.save();
    canvas.translate(size.width * 0.5, size.height * 0.4);
    
    final Rect lemonRect = Rect.fromLTWH(-lemonWidth / 2, -lemonHeight, lemonWidth, lemonHeight * 2);
    canvas.drawArc(lemonRect, 0, math.pi, true, paint);
    
    // Juice drops falling
    if (squeeze > 0.5) {
      final double dropProgress = ((squeeze - 0.5) * 2.0); // 0 to 1
      canvas.drawCircle(Offset(0, dropProgress * size.height * 0.3), size.width * 0.02, fillPaint);
      canvas.drawCircle(Offset(-size.width * 0.1, dropProgress * size.height * 0.2), size.width * 0.015, fillPaint);
      canvas.drawCircle(Offset(size.width * 0.1, dropProgress * size.height * 0.25), size.width * 0.015, fillPaint);
    }
    
    canvas.restore();
    
    // Squeezing fingers (simple lines compressing)
    final double fingerX = size.width * 0.2 - (squeeze * size.width * 0.05);
    canvas.drawLine(Offset(fingerX, size.height * 0.3), Offset(size.width * 0.5 - lemonWidth / 2, size.height * 0.4), paint);
    canvas.drawLine(Offset(size.width - fingerX, size.height * 0.3), Offset(size.width * 0.5 + lemonWidth / 2, size.height * 0.4), paint);
  }

  void _drawStrain(Canvas canvas, Size size, Paint paint, Paint fillPaint) {
    // Colander
    final Rect colanderRect = Rect.fromLTWH(size.width * 0.2, size.height * 0.4, size.width * 0.6, size.height * 0.3);
    canvas.drawArc(colanderRect, 0, math.pi, false, paint);
    canvas.drawLine(Offset(size.width * 0.1, size.height * 0.55), Offset(size.width * 0.9, size.height * 0.55), paint); // rim
    
    // Holes in colander
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 5; j++) {
        final double hx = size.width * 0.3 + (j * size.width * 0.1);
        final double hy = size.height * 0.6 + (i * size.height * 0.05);
        // Only draw if inside the arc
        if (hx > size.width * 0.25 && hx < size.width * 0.75) {
          canvas.drawCircle(Offset(hx, hy), size.width * 0.01, fillPaint);
        }
      }
    }
    
    // Water falling through
    final double fall = (value * size.height * 0.2) % (size.height * 0.2);
    for (int i = 0; i < 4; i++) {
      final double wx = size.width * 0.35 + (i * size.width * 0.1);
      final double wy = size.height * 0.7 + fall;
      canvas.drawLine(Offset(wx, wy), Offset(wx, wy + size.height * 0.05), paint..strokeWidth = size.width * 0.015);
    }
  }

  void _drawArrange(Canvas canvas, Size size, Paint paint, Paint fillPaint) {
    // Baking tray
    final Rect trayRect = Rect.fromLTWH(size.width * 0.1, size.height * 0.7, size.width * 0.8, size.height * 0.1);
    canvas.drawRRect(RRect.fromRectAndRadius(trayRect, const Radius.circular(4)), paint);
    
    // Items appearing one by one (3 columns, 2 rows)
    final int itemIndex = (value * 6).floor(); // 0 to 5
    
    // Grid settings
    final double itemWidth = size.width * 0.15;
    final double itemHeight = size.height * 0.08;
    final double spacingX = size.width * 0.25;
    final double spacingY = size.height * 0.15;
    
    // Starting X and Y to center the grid 3x2
    final double startX = size.width * 0.5 - spacingX; // middle column is at 0.5
    final double startY = size.height * 0.45 - spacingY / 2; // middle between 2 rows

    for (int i = 0; i <= 5; i++) {
      if (i <= itemIndex) {
        final double cx = startX + (i % 3) * spacingX;
        final double cy = startY + (i ~/ 3) * spacingY;
        
        // Pop in animation
        double scale = 1.0;
        if (i == itemIndex) {
          final double progress = (value * 6) - i;
          scale = progress; // 0 to 1
        }
        
        canvas.save();
        canvas.translate(cx, cy);
        canvas.scale(scale);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-itemWidth/2, -itemHeight/2, itemWidth, itemHeight), const Radius.circular(4)), fillPaint);
        canvas.restore();
      }
    }
  }

  void _drawWhisk(Canvas canvas, Size size, Paint paint, Paint fillPaint) {
    // Bowl
    final Rect bowlRect = Rect.fromLTWH(size.width * 0.1, size.height * 0.4, size.width * 0.8, size.height * 0.5);
    canvas.drawArc(bowlRect, 0, math.pi, false, paint);
    
    // Whisk moving fast in a figure-8 or circle
    canvas.save();
    final double wx = math.sin(value * math.pi * 8) * (size.width * 0.15);
    final double wy = math.cos(value * math.pi * 4) * (size.height * 0.05);
    canvas.translate(size.width * 0.5 + wx, size.height * 0.6 + wy);
    
    // Whisk handle
    canvas.drawLine(Offset(0, -size.height * 0.3), Offset(0, -size.height * 0.1), paint..strokeWidth = size.width * 0.04);
    // Whisk loops
    final Rect loop1 = Rect.fromLTWH(-size.width * 0.05, -size.height * 0.1, size.width * 0.1, size.height * 0.2);
    final Rect loop2 = Rect.fromLTWH(-size.width * 0.1, -size.height * 0.1, size.width * 0.2, size.height * 0.2);
    canvas.drawArc(loop1, 0, math.pi * 2, false, paint..strokeWidth = size.width * 0.015);
    canvas.drawArc(loop2, 0, math.pi * 2, false, paint..strokeWidth = size.width * 0.015);
    canvas.restore();

    // Bubbles
    final double b1Y = (value * size.height * 0.3) % (size.height * 0.3);
    final double b2Y = ((value + 0.5) * size.height * 0.3) % (size.height * 0.3);
    canvas.drawCircle(Offset(size.width * 0.3, size.height * 0.6 - b1Y), size.width * 0.03, fillPaint);
    canvas.drawCircle(Offset(size.width * 0.7, size.height * 0.5 - b2Y), size.width * 0.02, fillPaint);
  }

  void _drawGrate(Canvas canvas, Size size, Paint paint, Paint fillPaint) {
    // Grater (Pyramid shape)
    final Path grater = Path()
      ..moveTo(size.width * 0.4, size.height * 0.2)
      ..lineTo(size.width * 0.6, size.height * 0.2)
      ..lineTo(size.width * 0.7, size.height * 0.8)
      ..lineTo(size.width * 0.3, size.height * 0.8)
      ..close();
    canvas.drawPath(grater, paint..strokeWidth = size.width * 0.03);
    
    // Grater handle
    canvas.drawArc(Rect.fromLTWH(size.width * 0.4, size.height * 0.1, size.width * 0.2, size.height * 0.2), math.pi, math.pi, false, paint);
    
    // Grater holes
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 2; j++) {
        canvas.drawCircle(Offset(size.width * 0.45 + j * size.width * 0.1, size.height * 0.3 + i * size.height * 0.12), size.width * 0.015, fillPaint);
      }
    }
    
    // Cheese/Carrot moving down
    final double moveY = (math.sin(value * math.pi * 4) + 1.0) / 2.0 * size.height * 0.3;
    final Rect food = Rect.fromLTWH(size.width * 0.65, size.height * 0.3 + moveY, size.width * 0.15, size.height * 0.1);
    canvas.drawRRect(RRect.fromRectAndRadius(food, const Radius.circular(4)), fillPaint);
    
    // Falling pieces
    for (int i = 0; i < 4; i++) {
      final double fallProgress = (value + (i * 0.25)) % 1.0;
      final double dx = size.width * 0.4 + (math.sin(value * math.pi * 8 + i) * size.width * 0.1);
      final double dy = size.height * 0.6 + (fallProgress * size.height * 0.4);
      canvas.drawRect(Rect.fromLTWH(dx, dy, size.width * 0.015, size.height * 0.03), fillPaint);
    }
  }

  void _drawCrackEgg(Canvas canvas, Size size, Paint paint, Paint fillPaint) {
    // Bowl
    final Rect bowlRect = Rect.fromLTWH(size.width * 0.2, size.height * 0.6, size.width * 0.6, size.height * 0.3);
    canvas.drawArc(bowlRect, 0, math.pi, false, paint);
    canvas.drawLine(Offset(size.width * 0.2, size.height * 0.75), Offset(size.width * 0.8, size.height * 0.75), paint);
    
    // Egg cracking
    // 0 to 0.5: splitting open
    // 0.5 to 1.0: falling yolk
    
    final double split = value < 0.5 ? value * 2 : 1.0; // 0 to 1
    final double fall = value > 0.5 ? (value - 0.5) * 2 : 0.0; // 0 to 1
    
    final double eggLeftX = size.width * 0.5 - (split * size.width * 0.1);
    final double eggRightX = size.width * 0.5 + (split * size.width * 0.1);
    
    // Left Shell
    canvas.save();
    canvas.translate(eggLeftX, size.height * 0.4);
    canvas.rotate(-split * math.pi * 0.2); // tilt
    final Path shellLeft = Path()
      ..moveTo(0, -size.height * 0.15)
      ..quadraticBezierTo(-size.width * 0.15, -size.height * 0.15, -size.width * 0.15, 0)
      ..quadraticBezierTo(-size.width * 0.15, size.height * 0.15, 0, size.height * 0.15)
      // crack edge
      ..lineTo(-size.width * 0.05, size.height * 0.05)
      ..lineTo(0, 0)
      ..lineTo(-size.width * 0.05, -size.height * 0.05)
      ..close();
    canvas.drawPath(shellLeft, paint);
    canvas.restore();
    
    // Right Shell
    canvas.save();
    canvas.translate(eggRightX, size.height * 0.4);
    canvas.rotate(split * math.pi * 0.2); // tilt
    final Path shellRight = Path()
      ..moveTo(0, -size.height * 0.15)
      ..quadraticBezierTo(size.width * 0.15, -size.height * 0.15, size.width * 0.15, 0)
      ..quadraticBezierTo(size.width * 0.15, size.height * 0.15, 0, size.height * 0.15)
      // crack edge
      ..lineTo(size.width * 0.05, size.height * 0.05)
      ..lineTo(0, 0)
      ..lineTo(size.width * 0.05, -size.height * 0.05)
      ..close();
    canvas.drawPath(shellRight, paint);
    canvas.restore();
    
    // Yolk falling
    if (split == 1.0 && fall > 0.0) {
      final double yolkY = size.height * 0.4 + (fall * size.height * 0.3);
      final double yolkScale = 1.0 - (fall * 0.5); // elongates as it falls
      canvas.drawOval(Rect.fromCenter(center: Offset(size.width * 0.5, yolkY), width: size.width * 0.1, height: size.height * 0.1 * yolkScale), fillPaint);
    }
  }

  void _drawGeneral(Canvas canvas, Size size, Paint paint, Paint fillPaint) {
    // Book flipping pages
    canvas.save();
    canvas.translate(size.width * 0.5, size.height * 0.6);
    
    // Left page
    final Path leftPage = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-size.width * 0.2, size.height * 0.1, -size.width * 0.4, 0)
      ..lineTo(-size.width * 0.4, -size.height * 0.4)
      ..quadraticBezierTo(-size.width * 0.2, -size.height * 0.3, 0, -size.height * 0.4)
      ..close();
    canvas.drawPath(leftPage, paint);
    
    // Right page
    final Path rightPage = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(size.width * 0.2, size.height * 0.1, size.width * 0.4, 0)
      ..lineTo(size.width * 0.4, -size.height * 0.4)
      ..quadraticBezierTo(size.width * 0.2, -size.height * 0.3, 0, -size.height * 0.4)
      ..close();
    canvas.drawPath(rightPage, paint);
    
    // Flipping page
    final double flip = value * math.pi; // 0 to pi
    final double flipX = math.cos(flip) * (size.width * 0.4);
    final double flipY = math.sin(flip) * (size.height * 0.1);
    
    final Path flipPage = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(flipX * 0.5, flipY, flipX, 0)
      ..lineTo(flipX, -size.height * 0.4)
      ..quadraticBezierTo(flipX * 0.5, -size.height * 0.4 + flipY, 0, -size.height * 0.4)
      ..close();
      
    // Fill background of flipping page to hide lines behind it
    canvas.drawPath(flipPage, Paint()..color = AppColors.greenPrimary..style = PaintingStyle.fill);
    canvas.drawPath(flipPage, paint);
    
    // Spine
    canvas.drawLine(const Offset(0, 0), Offset(0, -size.height * 0.4), paint);
    
    canvas.restore();
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final Path path = Path();
    for (int i = 0; i < 8; i++) {
      final double r = i % 2 == 0 ? radius : radius * 0.4;
      final double angle = i * math.pi / 4;
      final double x = center.dx + math.cos(angle) * r;
      final double y = center.dy + math.sin(angle) * r;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }


  @override
  bool shouldRepaint(covariant _RecipeAnimationsPainter oldDelegate) {
    return oldDelegate.value != value || oldDelegate.actionType != actionType;
  }
}
