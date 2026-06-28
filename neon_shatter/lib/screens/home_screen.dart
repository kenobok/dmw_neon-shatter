import 'package:flutter/material.dart';
import 'package:neon_shatter/audio/sound_manager.dart';
import 'package:neon_shatter/game/game_modes.dart';
import '../widgets/background.dart';
import '../widgets/game_mode_button.dart';
import '../widgets/start_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? gameMode;

  @override
  void initState() {
    super.initState();
    // ✅ Play intro once when home screen first loads
    SoundManager.instance.playIntro();
  }

  @override
  void dispose() {
    // ✅ Stop intro when navigating to game so it doesn't bleed into gameplay
    SoundManager.instance.stopIntro();
    super.dispose();
  }

  void setGameMode(String mode) {
    setState(() => gameMode = mode);
  }

  GameMode _resolveMode() {
    switch (gameMode) {
      case "Shifting":
        return GameMode.shifting;
      case "Freefall":
        return GameMode.freefall;
      case "Blockade":
      default:
        return GameMode.blockade;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const GameBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "NEON SHATTER",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        foreground: Paint()
                          ..shader = const LinearGradient(
                            colors: <Color>[
                              Color(0xFFFF3C3C),
                              Color(0xFFFFF700),
                              Color(0xFF00FFD5),
                            ],
                          ).createShader(const Rect.fromLTWH(0, 0, 300, 0)),
                        shadows: const [
                          Shadow(
                            blurRadius: 20,
                            color: Colors.cyanAccent,
                            offset: Offset(0, 0),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        GameModeButton(
                          text: "Blockade",
                          selected: gameMode == "Blockade",
                          onPressed: () => setGameMode("Blockade"),
                        ),
                        GameModeButton(
                          text: "Shifting",
                          selected: gameMode == "Shifting",
                          onPressed: () => setGameMode("Shifting"),
                        ),
                        GameModeButton(
                          text: "Freefall",
                          selected: gameMode == "Freefall",
                          onPressed: () => setGameMode("Freefall"),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 300),
                      opacity: gameMode != null ? 1 : 0.7,
                      child: Text(
                        gameMode == null
                            ? "Select a game mode"
                            : "Selected mode: $gameMode",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          foreground: Paint()
                            ..shader = const LinearGradient(
                              colors: <Color>[
                                Color.fromARGB(255, 112, 0, 93),
                                Color.fromARGB(255, 145, 0, 0),
                                Color(0xFF00FFD5),
                              ],
                            ).createShader(const Rect.fromLTWH(0, 0, 300, 0)),
                          shadows: const [
                            Shadow(
                              blurRadius: 20,
                              color: Color.fromARGB(255, 255, 255, 255),
                              offset: Offset(0, 0),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    if (gameMode != null)
                      StartButton(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            "/game",
                            arguments: _resolveMode(),
                          );
                        },
                      ),

                    const SizedBox(height: 50),

                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 16,
                      runSpacing: 12,
                      children: [
                        _menuButton(Icons.info, "About", "/info"),
                        _menuButton(Icons.emoji_events, "Achievement", "/achievement"),
                        _menuButton(Icons.help, "Help", "/help"),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuButton(IconData icon, String tooltip, String route) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, route),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white12,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.cyanAccent, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.cyanAccent, size: 28),
            const SizedBox(height: 4),
            Text(tooltip,
                style: const TextStyle(
                    color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}