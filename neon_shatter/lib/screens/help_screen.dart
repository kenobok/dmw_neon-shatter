import 'package:flutter/material.dart';
import '../widgets/background.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Help', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          /// BACKGROUND
          const GameBackground(),

          /// CONTENT
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Goal",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Ensure the ball always bounces on the paddle. Break all the bricks in each level to set a high score.",
                    style: TextStyle(color: Colors.white)
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Game Mode",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "• Blockade: Have 5 rows of bricks, if all bricks are broken, player advances to the next level.\n"
                    "• Shifting: Begins with 1 row of bricks and the number of rows increases in every level.\n"
                    "• Freefall: Begins with 1 row of bricks and the rows increase every 5 seconds or less when you score higher.",
                    style: TextStyle(color: Colors.white)
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Controls",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
            
                  /// CONTROL ICONS
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.close, color: Colors.red),
                          SizedBox(width: 6),
                          Text("Exit the game", style: TextStyle(color: Colors.white)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: const [
                          Icon(Icons.pause, color: Colors.lightGreenAccent), // Pause icon placeholder
                          SizedBox(width: 6),
                          Text("Pause the game", style: TextStyle(color: Colors.white)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: const [
                          Icon(Icons.volume_up, color: Color.fromARGB(255, 53, 53, 53)),
                          SizedBox(width: 6),
                          Text("Mute/Unmute the game", style: TextStyle(color: Colors.white)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: const [
                          Icon(Icons.circle, color: Colors.red), // Ball speed 🔴
                          SizedBox(width: 6),
                          Text("Change ball speed", style: TextStyle(color: Colors.white)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: const [
                          Icon(Icons.horizontal_rule, color: Colors.white),
                          SizedBox(width: 6),
                          Text("Move paddle left/right by dragging", style: TextStyle(color: Colors.white)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}