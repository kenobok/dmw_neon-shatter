import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flutter/material.dart' show Colors, Color;
import 'package:neon_shatter/audio/sound_manager.dart';
import '../components/brick.dart';
import '../game_modes.dart';

class BrickManager extends Component {
  List<Brick> bricks = [];
  GameMode mode;

  int columns = 9;
  double startY = 110;

  // FREEFALL state
  double _freefallTimer = 0.0;
  double _freefallInterval = 5.0;
  int _freefallNextRow = 0;
  int _lastScoreThreshold = 0;

  // SHIFTING accumulated time
  double _shiftTime = 0.0;

  // ✅ Deferred sound — fired via microtask after the game loop tick completes
  // This ensures AudioPool.start() is called on the platform thread, not inside
  // the Flame update loop, which is required for reliable audio on Android
  _PendingSound _pendingSound = _PendingSound.none;

  final _normalPaint = Paint();
  final _borderPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0
    ..color = const Color(0x33FFFFFF);

  BrickManager(this.mode);

  void Function()? onAllBricksCleared;
  void Function()? onBricksTouchedPaddle;

  final _colors = [
    Colors.black,
    const Color(0xFF00FF08),
    const Color(0xFF7F0096),
    Colors.yellow,
    Colors.white,
    Colors.brown,
  ];

  final _random = Random();

  @override
  Future<void> onLoad() async {
    createStage(1);
  }

  // ─── createStage ──────────────────────────────────────────────────────────

  void createStage(int stage) {
    bricks.clear();

    final game = parent as dynamic;
    const double brickWidth = 40;
    const double brickHeight = 25;
    final double totalWidth = columns * brickWidth;
    final double startX = (game.size.x - totalWidth) / 2;

    if (mode == GameMode.blockade) {
      _spawnRows(numRows: 5, startX: startX, brickWidth: brickWidth,
          brickHeight: brickHeight);
    } else if (mode == GameMode.shifting) {
      _spawnRows(numRows: stage, startX: startX, brickWidth: brickWidth,
          brickHeight: brickHeight);
    } else if (mode == GameMode.freefall) {
      _freefallTimer = 0.0;
      _freefallNextRow = 0;
      _lastScoreThreshold = 0;
      _freefallInterval = 5.0;
      _spawnFreefallRow(startX: startX, brickWidth: brickWidth,
          brickHeight: brickHeight);
    }
  }

  // ─── Spawn helpers ────────────────────────────────────────────────────────

  void _spawnRows({
    required int numRows,
    required double startX,
    required double brickWidth,
    required double brickHeight,
  }) {
    for (int r = 0; r < numRows; r++) {
      for (int c = 0; c < columns; c++) {
        final isRed = _random.nextDouble() < 0.05;
        bricks.add(Brick(
          x: startX + c * brickWidth,
          y: startY + r * brickHeight,
          row: r,
          column: c,
          color: isRed
              ? const Color(0xFFFF1100)
              : _colors[_random.nextInt(_colors.length)],
          isSpecial: isRed,
        ));
      }
    }
  }

  void _spawnFreefallRow({
    required double startX,
    required double brickWidth,
    required double brickHeight,
  }) {
    for (final brick in bricks) {
      brick.y += brickHeight;
    }
    for (int c = 0; c < columns; c++) {
      final isRed = _random.nextDouble() < 0.05;
      bricks.add(Brick(
        x: startX + c * brickWidth,
        y: startY,
        row: _freefallNextRow,
        column: c,
        color: isRed
            ? const Color(0xFFFF1100)
            : _colors[_random.nextInt(_colors.length)],
        isSpecial: isRed,
      ));
    }
    _freefallNextRow++;
  }

  // ─── Brick hit ────────────────────────────────────────────────────────────

  void onBrickHit(Brick brick) {
    final game = parent as dynamic;

    if (brick.isSpecial) {
      _pendingSound = _PendingSound.special;
      for (final b in bricks) {
        if (!b.destroyed && (b.row == brick.row || b.column == brick.column)) {
          b.destroyed = true;
          game.addScore(10);
        }
      }
    } else {
      if (!brick.destroyed) {
        _pendingSound = _PendingSound.normal;
        brick.destroyed = true;
        game.addScore(10);
      }
    }

    bricks.removeWhere((b) => b.destroyed);

    if (bricks.isEmpty && onAllBricksCleared != null) {
      onAllBricksCleared!();
    }
  }

  // ─── Render ───────────────────────────────────────────────────────────────

  @override
  void render(Canvas canvas) {
    for (final brick in bricks) {
      _normalPaint.color = brick.color;
      canvas.drawRect(brick.rect, _normalPaint);
      canvas.drawRect(brick.rect, _borderPaint);
    }
  }

  // ─── Update ───────────────────────────────────────────────────────────────

  @override
  void update(double dt) {
    // ✅ Dispatch pending sound after current tick via microtask
    if (_pendingSound != _PendingSound.none) {
      final sound = _pendingSound;
      _pendingSound = _PendingSound.none;
      Future.microtask(() {
        if (sound == _PendingSound.special) {
          SoundManager.instance.playSpecialBrickBreak();
        } else {
          SoundManager.instance.playBrickBreak();
        }
      });
    }

    final game = parent as dynamic;
    if (mode == GameMode.shifting) {
      _updateShifting(dt, game);
    } else if (mode == GameMode.freefall) {
      _updateFreefall(dt, game);
    }
  }

  void _updateShifting(double dt, dynamic game) {
    _shiftTime += dt;
    final double speed = 30.0 + (game.stage * 5.0);
    const double brickWidth = 40;
    final double totalWidth = columns * brickWidth;
    final double startX = (game.size.x - totalWidth) / 2;

    for (final brick in bricks) {
      final double phase = brick.row * 0.4;
      brick.x = startX +
          brick.column * brickWidth +
          sin(_shiftTime * 1.5 + phase) * speed;
    }

    _checkBricksPaddleCollision(game);
  }

  void _updateFreefall(double dt, dynamic game) {
    int currentThreshold = game.score ~/ 1000;
    if (currentThreshold > _lastScoreThreshold) {
      int gained = currentThreshold - _lastScoreThreshold;
      _freefallInterval =
          (_freefallInterval - gained * 0.5).clamp(1.0, 5.0);
      _lastScoreThreshold = currentThreshold;
      game.saveFreefallStage(currentThreshold + 1);
    }

    _freefallTimer += dt;
    if (_freefallTimer >= _freefallInterval) {
      _freefallTimer = 0.0;
      const double brickWidth = 40;
      final double totalWidth = columns * brickWidth;
      final double startX = (game.size.x - totalWidth) / 2;
      _spawnFreefallRow(
        startX: startX,
        brickWidth: brickWidth,
        brickHeight: 25,
      );
    }

    _checkBricksPaddleCollision(game);
  }

  void _checkBricksPaddleCollision(dynamic game) {
    final double paddleTop = (game.paddle as dynamic).position.y as double;
    for (final brick in bricks) {
      if (brick.y + brick.height >= paddleTop) {
        if (onBricksTouchedPaddle != null) onBricksTouchedPaddle!();
        return;
      }
    }
  }
}

enum _PendingSound { none, normal, special }