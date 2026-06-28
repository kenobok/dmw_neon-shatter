import 'package:flutter/material.dart';
import '../game/neon_shatter_game.dart';

class BallSpeedOverlay extends StatelessWidget {
  final NeonShatterGame game;

  const BallSpeedOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    // Ball speed options
    final List<double> speeds = [0.5, 1.0, 1.5, 2.0, 2.5, 3.0];

    return Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.cyanAccent, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Ball Speed',
              style: TextStyle(
                color: Colors.cyanAccent,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 16,
              children: speeds.map((speed) {
                bool isSelected = game.ballSpeedMultiplier == speed;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isSelected ? Colors.cyanAccent : Colors.white12,
                    ),
                    onPressed: () {
                      // Change the ball speed in game
                      game.changeBallSpeed(speed);
                      game.gamePausedByOverlay = false;
                      // Remove overlay automatically
                      game.overlays.remove("ballSpeed");
                    },
                    child: Text(
                      "${speed}x",
                      style: TextStyle(
                        color: isSelected ? Colors.black : Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}