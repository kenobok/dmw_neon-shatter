import 'package:audioplayers/audioplayers.dart';
import 'package:flame_audio/flame_audio.dart';

class SoundManager {
  SoundManager._();
  static final SoundManager instance = SoundManager._();

  bool _muted = false;
  AudioPlayer? _introPlayer;
  AudioPool? _bbPool;
  AudioPool? _bb2Pool;

  bool get isMuted => _muted;

  Future<void> preload() async {
    await FlameAudio.audioCache.loadAll([
      'intro.wav',
      'bb.wav',
      'bb2.wav',
      'll.wav',
      'go.wav',
    ]);

    // ✅ AudioPool reuses a fixed set of AudioPlayers — prevents instance
    // buildup on rapid brick breaks (e.g. special brick clearing a row)
    _bbPool = await FlameAudio.createPool('bb.wav', maxPlayers: 6);
    _bb2Pool = await FlameAudio.createPool('bb2.wav', maxPlayers: 2);
  }

  void setMuted(bool muted) {
    _muted = muted;
    _introPlayer?.setVolume(muted ? 0 : 0.7);
  }

  // ─── Intro ────────────────────────────────────────────────────────────────

  Future<void> playIntro() async {
    if (_muted) return;
    await stopIntro();
    _introPlayer = await FlameAudio.play('intro.wav', volume: 0.7);
  }

  Future<void> stopIntro() async {
    await _introPlayer?.stop();
    await _introPlayer?.dispose();
    _introPlayer = null;
  }

  // ─── Gameplay sounds ──────────────────────────────────────────────────────

  void playBrickBreak() {
    if (_muted) return;
    // ✅ Pool.start() is fire-and-forget — reuses existing players, no allocation
    _bbPool?.start(volume: 0.8);
  }

  void playSpecialBrickBreak() {
    if (_muted) return;
    _bb2Pool?.start(volume: 1.0);
  }

  void playLifeLost() {
    if (_muted) return;
    FlameAudio.play('ll.wav', volume: 1.0);
  }

  void playGameOver() {
    if (_muted) return;
    FlameAudio.play('go.wav', volume: 1.0);
  }
}