import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:neon_shatter/audio/sound_manager.dart';
import 'package:neon_shatter/game/game_modes.dart';
import 'screens/home_screen.dart';
import 'screens/game_screen.dart';
import 'screens/info_screen.dart';
import 'screens/help_screen.dart';
import 'screens/achievement_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Lock the app to portrait mode on all screens
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ✅ Preload all sounds once at startup — eliminates first-play lag
  await SoundManager.instance.preload();

  runApp(const NeonShatter());
}

class NeonShatter extends StatelessWidget {
  const NeonShatter({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Neon Shatter",
      routes: {
        "/": (context) => const HomeScreen(),
        "/info": (context) => const InfoScreen(),
        "/help": (context) => const HelpScreen(),
        "/achievement": (context) => const AchievementsScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == "/game") {
          final mode = settings.arguments as GameMode;
          return MaterialPageRoute(
            builder: (_) => GameScreen(mode: mode),
          );
        }
        return null;
      },
    );
  }
}