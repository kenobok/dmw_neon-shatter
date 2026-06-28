import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';

class Paddle extends RectangleComponent {
  // Tracks how fast and in which direction the paddle is moving this frame
  double velocityX = 0.0;
  double _prevX = 0.0;

  Paddle()
      : super(
          size: Vector2(90, 18),
          anchor: Anchor.topLeft,
          paint: Paint()..color = Colors.white,
        );

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    final game = parent as dynamic;

    // Clamp paddle within screen bounds
    if (position.x < 0) position.x = 0;
    if (position.x + width > game.size.x) position.x = game.size.x - width;

    // ✅ Calculate paddle velocity this frame (pixels per second)
    velocityX = dt > 0 ? (position.x - _prevX) / dt : 0.0;
    _prevX = position.x;

    // Keep game's paddleDeltaX in sync so Ball can read it
    game.paddleDeltaX = velocityX;
  }
}