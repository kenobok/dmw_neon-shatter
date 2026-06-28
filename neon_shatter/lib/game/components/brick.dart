import 'dart:ui';
import 'package:flame/components.dart';

/// Plain data class — NOT a Flame component.
/// No update(), no render(), no component tree overhead.
/// BrickManager owns all bricks and renders them in one pass.
class Brick {
  double x;
  double y;
  final double width;
  final double height;
  final int row;
  final int column;
  final Color color;
  final bool isSpecial;
  bool destroyed = false;

  Brick({
    required this.x,
    required this.y,
    required this.row,
    required this.column,
    required this.color,
    this.width = 35,
    this.height = 15,
    this.isSpecial = false,
  });

  /// Convenience rect for collision and rendering
  Rect get rect => Rect.fromLTWH(x, y, width, height);

  /// Center position for particle spawn
  Vector2 get center => Vector2(x + width / 2, y + height / 2);
}