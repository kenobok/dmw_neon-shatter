import 'package:flutter/material.dart';
import '../game/neon_shatter_game.dart';

class HUDOverlay extends StatefulWidget {
  final NeonShatterGame game;
  const HUDOverlay({super.key, required this.game});

  @override
  State<HUDOverlay> createState() => _HUDOverlayState();
}

class _HUDOverlayState extends State<HUDOverlay> {
  int score = 0;
  int stage = 1;
  int lives = 3;

  @override
  void initState() {
    super.initState();
    // Listen to game updates
    widget.game.addListener(_updateHUD);
    _updateHUD(); // initial values
  }

  @override
  void dispose() {
    widget.game.removeListener(_updateHUD);
    super.dispose();
  }

  void _updateHUD() {
    setState(() {
      score = widget.game.score;
      stage = widget.game.stage;
      lives = widget.game.lives;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 50,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(8)),
          border: Border.all(color: Colors.cyanAccent, width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _hudItem("Score:", score.toString()),
            _hudItem("Level:", stage.toString()),
            _hudItem("Lives:", lives.toString()),
          ],
        ),
      ),
    );
  }

  Widget _hudItem(String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
              color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ],
    );
  }
}