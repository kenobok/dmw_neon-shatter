import 'package:flutter/material.dart';
import 'package:neon_shatter/game/neon_shatter_game.dart';
import '../game/neon_shatter_game.dart';

class LifeLostOverlay extends StatelessWidget {
  final NeonShatterGame game;

  const LifeLostOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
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
              'Life Lost!',
              style: TextStyle(
                color: Colors.cyanAccent,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 16,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyanAccent,
                  ),
                  onPressed: () {
                    // Continue game
                    game.resumeAfterLifeLost();
                    game.gamePausedByOverlay = false;
                    game.overlays.remove('lifeLost');
                  },
                  child: const Text(
                    'Continue',
                    style: TextStyle(color: Colors.black, fontSize: 18),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orangeAccent,
                  ),
                  onPressed: () {
                    // Restart game
                    game.restartGame();
                    game.gamePausedByOverlay = false;
                    game.overlays.remove('lifeLost');
                  },
                  child: const Text(
                    'Restart',
                    style: TextStyle(color: Colors.black, fontSize: 18),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20,),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              onPressed: () {
                // Exit game
                Navigator.pop(context); // exit current screen
              },
              child: const Text(
                'Exit',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
