import 'dart:math' show sin, cos, sqrt;
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import 'package:neon_shatter/game/components/particle_explosion.dart';
import 'package:neon_shatter/game/systems/brick_manager.dart';
import 'brick.dart';
import 'paddle.dart';

class Ball extends CircleComponent with CollisionCallbacks {
  Vector2 baseSpeed = Vector2(250, -250);
  late Vector2 velocity;

  Ball()
      : super(
          radius: 8,
          anchor: Anchor.center,
          paint: Paint()..color = const Color(0xFFFF1100),
        );

  @override
  Future<void> onLoad() async {
    // Only one hitbox — used solely for paddle collision
    add(CircleHitbox());
    velocity = baseSpeed.clone();
  }

  @override
  void update(double dt) {
    super.update(dt);
    final game = parent as dynamic;

    position += velocity * dt;

    // ── Wall collisions ───────────────────────────────────────────────────
    if (position.x - radius <= 0) {
      position.x = radius;
      velocity.x = velocity.x.abs();
    }
    if (position.x + radius >= game.size.x) {
      position.x = game.size.x - radius;
      velocity.x = -velocity.x.abs();
    }
    if (position.y - radius <= game.minY) {
      position.y = game.minY + radius;
      velocity.y = velocity.y.abs();
    }

    // ── Bottom boundary → lose life ───────────────────────────────────────
    if (position.y - radius > game.size.y) {
      game.loseLife();
      reset();
      return;
    }

    // ── Manual brick collision — O(n), plain data, no Flame overhead ──────
    final brickManager = game.brickManager as BrickManager;
    final bricks = brickManager.bricks;

    for (int i = 0; i < bricks.length; i++) {
      final brick = bricks[i];
      if (brick.destroyed) continue;
      if (!_intersects(brick)) continue;

      _bounce(brick);
      brickManager.onBrickHit(brick);

      // Spawn particle at brick center
      game.add(ParticleExplosion(
        brick.center,
        brickColor: brick.color,
      ));

      break; // one brick per frame
    }
  }

  // ── Circle vs AABB ────────────────────────────────────────────────────────
  bool _intersects(Brick brick) {
    final closestX = position.x.clamp(brick.x, brick.x + brick.width);
    final closestY = position.y.clamp(brick.y, brick.y + brick.height);
    final dx = position.x - closestX;
    final dy = position.y - closestY;
    return (dx * dx + dy * dy) <= (radius * radius);
  }

  // ── Reflect off correct face ──────────────────────────────────────────────
  void _bounce(Brick brick) {
    final brickCenterX = brick.x + brick.width / 2;
    final brickCenterY = brick.y + brick.height / 2;
    final overlapX = (brick.width / 2 + radius) - (position.x - brickCenterX).abs();
    final overlapY = (brick.height / 2 + radius) - (position.y - brickCenterY).abs();

    if (overlapX < overlapY) {
      velocity.x *= -1;
    } else {
      velocity.y *= -1;
    }
  }

  // ── Paddle collision via Flame hitbox ────────────────────────────────────
  @override
  void onCollisionStart(Set<Vector2> points, PositionComponent other) {
    super.onCollisionStart(points, other);
    final game = parent as dynamic;

    if (other is Paddle) {
      final double hitFactor =
          ((position.x - other.position.x) / other.size.x) * 2 - 1;
      final double angleRad = hitFactor * 60.0 * (3.14159265 / 180);
      final double paddleInfluence =
          (other.velocityX * 0.04).clamp(-15.0, 15.0);
      final double finalAngleRad =
          angleRad + paddleInfluence * (3.14159265 / 180);

      final double speed = baseSpeed.length * game.ballSpeedMultiplier;
      velocity = Vector2(
        speed * sin(finalAngleRad),
        -speed * cos(finalAngleRad),
      );

      const double minVertical = 0.26;
      if (velocity.y.abs() < speed * minVertical) {
        velocity.y = -speed * minVertical;
        final double remaining = sqrt(speed * speed - velocity.y * velocity.y);
        velocity.x = velocity.x.sign * remaining;
      }

      position.y = other.position.y - radius - 1;
    }
  }

  void reset() {
    final game = parent as dynamic;
    position = Vector2(game.size.x / 2, game.size.y - 80);
    velocity = baseSpeed.clone() * game.ballSpeedMultiplier;
  }
}