import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:neon_shatter/game/game_modes.dart';
import 'package:neon_shatter/ui/life_lost_overlay.dart';
import 'package:neon_shatter/widgets/background.dart';
import '../game/neon_shatter_game.dart';
import '../ui/countdown_overlay.dart';
import '../ui/top_controls_overlay.dart';
import '../ui/hud_overlay.dart';
import '../ui/pause_overlay.dart';
import '../ui/game_over_overlay.dart';
import '../ui/exit_confirm_overlay.dart';
import '../ui/ball_speed_overlay.dart';

class GameScreen extends StatelessWidget {
  // ✅ Accept the selected mode from the menu screen
  final GameMode mode;

  const GameScreen({super.key, required this.mode});

  @override
  Widget build(BuildContext context) {
    // ✅ Pass the mode through instead of hardcoding GameMode.blockade
    final NeonShatterGame game = NeonShatterGame(mode: mode);

    return Scaffold(
      body: Stack(
        children: [
          const GameBackground(),
          SafeArea(
            child: GameWidget(
              game: game,
              overlayBuilderMap: {
                "countdown": (context, game) =>
                    CountdownOverlay(game: game as NeonShatterGame),
                "topControls": (context, game) =>
                    TopControlsOverlay(game: game as NeonShatterGame),
                "hud": (context, game) =>
                    HUDOverlay(game: game as NeonShatterGame),
                "pause": (context, game) =>
                    PauseOverlay(game: game as NeonShatterGame),
                "gameOver": (context, game) =>
                    GameOverOverlay(game: game as NeonShatterGame),
                "exitConfirm": (context, game) =>
                    ExitConfirmOverlay(game: game as NeonShatterGame),
                "ballSpeed": (context, game) =>
                    BallSpeedOverlay(game: game as NeonShatterGame),
                "lifeLost": (context, game) =>
                    LifeLostOverlay(game: game as NeonShatterGame),
              },
              initialActiveOverlays: const ["countdown", "topControls", "hud"],
            ),
          ),
        ],
      ),
    );
  }
}