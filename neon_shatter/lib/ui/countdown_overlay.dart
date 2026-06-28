import 'package:flutter/material.dart';
import '../game/neon_shatter_game.dart';

class CountdownOverlay extends StatefulWidget {
  final NeonShatterGame game;

  const CountdownOverlay({super.key, required this.game});

  @override
  State<CountdownOverlay> createState() => _CountdownOverlayState();
}

class _CountdownOverlayState extends State<CountdownOverlay> {
  int count = 3;

  @override
  void initState() {
    super.initState();
    widget.game.pauseEngine(); // pause the game while counting down
    startCountdown();
  }

  void startCountdown() async {
    while (count > 0) {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      setState(() {
        count--;
      });
    }

    // Countdown finished
    if (mounted) {
      // Hide overlay
      widget.game.overlays.remove('countdown');
      // Resume game
      widget.game.resumeEngine();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withOpacity(0.8),
          border: Border.all(color: Colors.cyanAccent, width: 2),
        ),
        child: Center(
          child: Text(
            count == 0 ? "GO!" : "$count",
            style: const TextStyle(
              fontSize: 40,
              color: Colors.cyanAccent,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}