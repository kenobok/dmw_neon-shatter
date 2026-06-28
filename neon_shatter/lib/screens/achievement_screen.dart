import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/background.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  String shiftingBestTime = '00:00';
  String freefallBestTime = '00:00';
  int blockadeHighScore = 0;
  int shiftingHighScore = 0;
  int freefallHighScore = 0;
  int blockadeMaxLevel = 1;
  int shiftingMaxLevel = 1;
  int freefallMaxLevel = 1;

  @override
  void initState() {
    super.initState();
    _loadAchievements();
  }

  Future<void> _loadAchievements() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      shiftingBestTime = prefs.getString('shiftingBestTime') ?? '00:00';
      freefallBestTime = prefs.getString('freefallBestTime') ?? '00:00';

      blockadeHighScore = prefs.getInt('blockadeHighScore') ?? 0;
      shiftingHighScore = prefs.getInt('shiftingHighScore') ?? 0;
      freefallHighScore = prefs.getInt('freefallHighScore') ?? 0;

      blockadeMaxLevel = prefs.getInt('blockadeMaxLevel') ?? 1;
      shiftingMaxLevel = prefs.getInt('shiftingMaxLevel') ?? 1;
      freefallMaxLevel = prefs.getInt('freefallMaxLevel') ?? 1;
    });
  }

  Widget _achievementCard(String title, Map<String, String> stats, BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 12),
      color: Colors.black.withOpacity(0.6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SizedBox(
        width: screenWidth * 0.85,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyanAccent)),
              const SizedBox(height: 10),
              ...stats.entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    "${e.key}: ${e.value}",
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Achievements",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          const GameBackground(),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _achievementCard("Blockade Mode", {
                      "High Score": "$blockadeHighScore",
                      "Max Level": "$blockadeMaxLevel",
                    }, context),
                    _achievementCard("Shifting Mode", {
                      "High Score": "$shiftingHighScore",
                      "Max Level": "$shiftingMaxLevel",
                    }, context),
                    _achievementCard("Freefall Mode", {
                      "High Score": "$freefallHighScore",
                      "Max Level": "$freefallMaxLevel",
                    }, context),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}