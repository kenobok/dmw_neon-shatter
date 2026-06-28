import 'dart:ui';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:neon_shatter/audio/sound_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'components/ball.dart';
import 'components/paddle.dart';
import 'systems/brick_manager.dart';
import 'game_modes.dart';

class NeonShatterGame extends FlameGame
    with HasCollisionDetection, PanDetector, ChangeNotifier {
  late Ball ball;
  late Paddle paddle;
  late BrickManager brickManager;

  int score = 0;
  int lives = 3;
  int stage = 1;

  bool paused = false;
  bool isMuted = false;
  double ballSpeedMultiplier = 1.0;

  bool gamePausedByOverlay = false;

  double paddleDeltaX = 0;

  GameMode mode;

  int _extraLivesAwarded = 0;
  double hudBottomY = 90;

  // Throttle HUD rebuilds
  int _lastNotifiedScore = 0;
  int _lastNotifiedLives = 3;
  int _lastNotifiedStage = 1;

  NeonShatterGame({required this.mode});

  // ─── SharedPreferences keys ───────────────────────────────────────────────

  String get _highScoreKey {
    switch (mode) {
      case GameMode.blockade: return 'blockadeHighScore';
      case GameMode.shifting: return 'shiftingHighScore';
      case GameMode.freefall: return 'freefallHighScore';
    }
  }

  String get _maxLevelKey {
    switch (mode) {
      case GameMode.blockade: return 'blockadeMaxLevel';
      case GameMode.shifting: return 'shiftingMaxLevel';
      case GameMode.freefall: return 'freefallMaxLevel';
    }
  }

  // ─── Persistence ──────────────────────────────────────────────────────────

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final savedHighScore = prefs.getInt(_highScoreKey) ?? 0;
    if (score > savedHighScore) await prefs.setInt(_highScoreKey, score);
    final savedMaxLevel = prefs.getInt(_maxLevelKey) ?? 1;
    if (stage > savedMaxLevel) await prefs.setInt(_maxLevelKey, stage);
  }

  void saveProgressOnExit() => _saveProgress();

  // ─── Throttled HUD notify ─────────────────────────────────────────────────

  void _notifyIfChanged() {
    if (score != _lastNotifiedScore ||
        lives != _lastNotifiedLives ||
        stage != _lastNotifiedStage) {
      _lastNotifiedScore = score;
      _lastNotifiedLives = lives;
      _lastNotifiedStage = stage;
      notifyListeners();
    }
  }

  // ─── Audio / speed ────────────────────────────────────────────────────────

  void toggleMute() {
    isMuted = !isMuted;
    SoundManager.instance.setMuted(isMuted);
    notifyListeners();
  }

  void changeBallSpeed(double multiplier) {
    double oldMultiplier = ballSpeedMultiplier;
    ballSpeedMultiplier = multiplier;
    ball.velocity = ball.velocity * (multiplier / oldMultiplier);
    notifyListeners();
    resumeEngine();
  }

  // ─── Engine ───────────────────────────────────────────────────────────────

  @override
  Color backgroundColor() => Colors.transparent;

  @override
  Future<void> onLoad() async {
    paddle = Paddle()..position = Vector2(size.x / 2 - 40, size.y - 70);
    ball = Ball()..position = Vector2(size.x / 2, size.y - 80);

    brickManager = BrickManager(mode)
      ..onAllBricksCleared = () {
        if (mode == GameMode.blockade) {
          stage++;
          brickManager.createStage(stage);
        } else if (mode == GameMode.shifting) {
          stage++;
          brickManager.createStage(stage);
        }
        notifyListeners();
      }
      ..onBricksTouchedPaddle = () {
        if (!gamePausedByOverlay) _triggerGameOver();
      };

    add(paddle);
    add(ball);
    add(brickManager);

    notifyListeners();
  }

  // ─── Score / stage ────────────────────────────────────────────────────────

  void addScore(int value) {
    score += value;

    int livesToAward = score ~/ 1000;
    if (livesToAward > _extraLivesAwarded) {
      lives += livesToAward - _extraLivesAwarded;
      _extraLivesAwarded = livesToAward;
    }

    _notifyIfChanged();
  }

  void saveFreefallStage(int newStage) {
    stage = newStage;
    _notifyIfChanged();
  }

  // ─── Life / game over ─────────────────────────────────────────────────────

  void loseLife() {
    lives--;
    SoundManager.instance.playLifeLost();
    _saveProgress();
    pauseEngine();
    gamePausedByOverlay = true;

    if (lives <= 0) {
      _saveProgress();
      SoundManager.instance.playGameOver();
      overlays.add('gameOver');
    } else {
      overlays.add('lifeLost');
    }

    notifyListeners();
  }

  void _triggerGameOver() {
    _saveProgress();
    SoundManager.instance.playGameOver();
    pauseEngine();
    gamePausedByOverlay = true;
    overlays.add('gameOver');
    notifyListeners();
  }

  // ─── Resume / restart ─────────────────────────────────────────────────────

  void resumeAfterLifeLost() {
    ball.position = Vector2(
      paddle.position.x + paddle.size.x / 2,
      paddle.position.y - ball.radius - 1,
    );
    ball.velocity = Vector2(
      250 * ballSpeedMultiplier,
      -250 * ballSpeedMultiplier,
    );
    resumeEngine();
  }

  void restartGame() {
    score = 0;
    lives = 3;
    stage = 1;
    _extraLivesAwarded = 0;
    _lastNotifiedScore = 0;
    _lastNotifiedLives = 3;
    _lastNotifiedStage = 1;
    gamePausedByOverlay = false;

    // ✅ bricks are plain data — just tell BrickManager to reset, no component cleanup needed
    brickManager.createStage(stage);

    ball.position = Vector2(size.x / 2, size.y - 80);
    ball.velocity = Vector2(
      250 * ballSpeedMultiplier,
      -250 * ballSpeedMultiplier,
    );
    paddle.position = Vector2(size.x / 2 - paddle.size.x / 2, size.y - 40);

    notifyListeners();
    resumeEngine();
  }

  void resetGame() {
    score = 0;
    stage = 1;
    lives = 3;
    _extraLivesAwarded = 0;
    brickManager.createStage(1);
    ball.reset();
    notifyListeners();
  }

  void nextStage() {
    stage++;
    brickManager.createStage(stage);
    notifyListeners();
  }

  // ─── Input ────────────────────────────────────────────────────────────────

  @override
  void onPanUpdate(DragUpdateInfo info) {
    paddle.position.x += info.delta.global.x;
    if (paddle.position.x < 0) paddle.position.x = 0;
    if (paddle.position.x + paddle.size.x > size.x)
      paddle.position.x = size.x - paddle.size.x;
  }

  double get minY => hudBottomY + 5;

  void showOverlay(String overlayName) {
    if (!gamePausedByOverlay) {
      pauseEngine();
      gamePausedByOverlay = true;
      overlays.add(overlayName);
    }
  }

  void hideOverlay(String overlayName) {
    overlays.remove(overlayName);
    gamePausedByOverlay = false;
    resumeEngine();
  }
}