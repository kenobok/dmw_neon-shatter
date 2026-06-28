import 'package:flutter/material.dart';

class GameModeButton extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback onPressed;

  const GameModeButton({
    super.key,
    required this.text,
    this.selected = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  colors: [Color(0xFFFF3C3C), Color(0xFF00FFD5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: selected ? null : Colors.white12,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? Colors.cyanAccent : Colors.white24,
            width: 2,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.cyanAccent.withOpacity(0.6),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: Colors.white24,
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Text(
          text,
          style: TextStyle(
            color: selected ? Colors.black : Colors.cyanAccent,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: 1.2,
            shadows: selected
                ? [
                    Shadow(
                      color: Colors.cyanAccent.withOpacity(0.7),
                      blurRadius: 8,
                      offset: Offset(0, 0),
                    )
                  ]
                : null,
          ),
        ),
      ),
    );
  }
}