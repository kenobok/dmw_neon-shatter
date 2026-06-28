import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'dart:math';

class ParticleExplosion extends PositionComponent {
  int _activeParticles = 0;

  /// [brickColor] — the color of the broken brick.
  /// Particles will be a mix of the brick color and complementary sparks.
  ParticleExplosion(Vector2 position, {required Color brickColor, int count = 25})
      : super(position: position) {
    _activeParticles = count;

    final rand = Random();

    // ✅ 70% particles match the brick color, 30% are white/yellow sparks
    // so the explosion feels like it came FROM that specific brick
    final colors = [
      brickColor,
      brickColor,
      brickColor,
      brickColor,
      brickColor,
      brickColor,
      brickColor,
      Colors.white,
      Colors.white,
      Colors.yellowAccent,
    ];

    for (int i = 0; i < count; i++) {
      final velocity = Vector2(
        rand.nextDouble() * 4 - 2,
        rand.nextDouble() * 4 - 2,
      );
      final color = colors[rand.nextInt(colors.length)];
      add(
        CircleParticle(
          position: Vector2.zero(),
          velocity: velocity,
          color: color,
          onDone: _onParticleDone,
        ),
      );
    }
  }

  void _onParticleDone() {
    _activeParticles--;
    if (_activeParticles <= 0) {
      removeFromParent();
    }
  }
}

class CircleParticle extends CircleComponent {
  Vector2 velocity;
  final VoidCallback onDone;

  CircleParticle({
    required Vector2 position,
    required this.velocity,
    required Color color,
    required this.onDone,
  }) : super(position: position, radius: 2, paint: Paint()..color = color);

  @override
  void update(double dt) {
    super.update(dt);
    position += velocity;
    opacity -= 0.04;

    if (opacity <= 0) {
      removeFromParent();
      onDone();
    }
  }
}