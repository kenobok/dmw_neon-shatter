import 'package:flutter/material.dart';
import '../game/neon_shatter_game.dart';

class TopControlsOverlay extends StatefulWidget {
  final NeonShatterGame game;

  const TopControlsOverlay({super.key, required this.game});

  @override
  State<TopControlsOverlay> createState() => _TopControlsOverlayState();
}

class _TopControlsOverlayState extends State<TopControlsOverlay> {
  @override
  Widget build(BuildContext context) {
    // ✅ ListenableBuilder rebuilds this widget whenever game.notifyListeners() fires
    return ListenableBuilder(
      listenable: widget.game,
      builder: (context, _) {
        final game = widget.game;
        final bool buttonsEnabled = !game.gamePausedByOverlay;

        return Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              borderRadius: const BorderRadius.only(
                bottomRight: Radius.circular(8),
                bottomLeft: Radius.circular(8),
              ),
              border: Border.all(color: Colors.cyanAccent, width: 2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                // ── Exit button ───────────────────────────────────────────────
                IconButton(
                  icon: const Icon(Icons.close,
                      color: Color.fromARGB(255, 255, 17, 0)),
                  onPressed: buttonsEnabled
                      ? () async {
                          game.pauseEngine();
                          game.gamePausedByOverlay = true;

                          bool? exit = await showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              backgroundColor: Colors.black87,
                              title: const Text('Exit Game?',
                                  style: TextStyle(color: Colors.white)),
                              content: const Text(
                                  'Are you sure you want to exit?',
                                  style: TextStyle(color: Colors.white70)),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('No',
                                      style:
                                          TextStyle(color: Colors.cyanAccent)),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, true),
                                  child: const Text('Yes',
                                      style:
                                          TextStyle(color: Colors.redAccent)),
                                ),
                              ],
                            ),
                          );

                          if (exit == true) {
                            game.saveProgressOnExit(); // ✅ save before leaving
                            Navigator.pop(context);
                          } else {
                            game.gamePausedByOverlay = false;
                            game.resumeEngine();
                          }
                        }
                      : null,
                ),

                // ── Pause / Resume button ────────────────────────────────────
                IconButton(
                  // ✅ reads game.paused which is now properly toggled
                  icon: Icon(
                    game.paused ? Icons.play_arrow : Icons.pause,
                    color: Colors.lightGreenAccent,
                  ),
                  onPressed: buttonsEnabled
                      ? () {
                          game.paused = true; // ✅ mark as paused
                          game.gamePausedByOverlay = true;
                          game.pauseEngine();
                          game.overlays.add("pause");
                          game.notifyListeners(); // ✅ trigger icon rebuild
                        }
                      : null,
                ),

                // ── Mute / Unmute button ─────────────────────────────────────
                IconButton(
                  // ✅ reads game.isMuted which toggleMute() flips + notifies
                  icon: Icon(
                    game.isMuted ? Icons.volume_off : Icons.volume_up,
                    color: const Color(0xFFC7C7C7),
                  ),
                  onPressed: buttonsEnabled ? game.toggleMute : null,
                ),

                // ── Ball speed button ────────────────────────────────────────
                IconButton(
                  icon: const Icon(Icons.circle, color: Color(0xFFFF1100)),
                  onPressed: buttonsEnabled
                      ? () {
                          game.pauseEngine();
                          game.gamePausedByOverlay = true;
                          game.overlays.add("ballSpeed");
                        }
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}