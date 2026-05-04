/// Abstraction for sound playback.
class SoundManager {
  bool _enabled = true;

  bool get enabled => _enabled;

  void setEnabled(bool value) {
    _enabled = value;
  }

  Future<void> playCardDeal() async {
    if (!_enabled) return;
    // TODO: Implement with audioplayers package
  }

  Future<void> playCardPlay() async {
    if (!_enabled) return;
    // TODO: Implement with audioplayers package
  }

  Future<void> playTrickWin() async {
    if (!_enabled) return;
    // TODO: Implement with audioplayers package
  }
}
