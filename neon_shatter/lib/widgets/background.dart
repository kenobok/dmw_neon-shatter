import 'dart:math';

import 'package:flutter/material.dart';

class GameBackground extends StatelessWidget {
  const GameBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [

        /// radial gradient background
        Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              radius: 1,
              colors: [
                Color(0xFF00CCFF),
                Color(0xFF6A00FF),
              ],
            ),
          ),
        ),

        /// dark overlay
        CustomPaint(
          painter: _GridPainter(),
          child: Container(),
        ),
      ],
    );
  }
}

class _GridPainter extends CustomPainter {
  final Paint _paint = Paint()
    ..color = Colors.white.withOpacity(0.05)
    ..strokeWidth = 1;

  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 40.0;

    // Draw vertical lines
    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), _paint);
    }

    // Draw horizontal lines
    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), _paint);
    }

    // Optional: add some moving diagonal lines for extra neon effect
    final random = Random();
    for (int i = 0; i < 20; i++) {
      final xStart = random.nextDouble() * size.width;
      final yStart = random.nextDouble() * size.height;
      final xEnd = xStart + 20;
      final yEnd = yStart + 20;
      canvas.drawLine(Offset(xStart, yStart), Offset(xEnd, yEnd),
          _paint..color = Colors.cyanAccent.withOpacity(0.1));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}