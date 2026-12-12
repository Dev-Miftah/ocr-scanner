import 'package:ocr_kit/ocr_kit.dart';

// Decides when the live document outline has been steady long enough to take the shot, and
// waits for the next page (outline moves away or disappears) before arming again.
class AutoCaptureTracker {
  new({this.requiredStableFrames = 8, this.tolerance = 0.02, this.releaseDistance = 0.15});

  final int requiredStableFrames;
  final double tolerance;
  final double releaseDistance;

  static const _framesMissingToRearm = 3;

  Quad? _last;
  Quad? _captured;
  int _stable = 0;
  int _missing = 0;

  bool get isArmed => _captured == null;

  double get progress => isArmed ? (_stable / requiredStableFrames).clamp(0, 1) : 0;

  bool update(Quad? quad) {
    if (quad == null) {
      _last = null;
      _stable = 0;
      if (++_missing >= _framesMissingToRearm) _captured = null;
      return false;
    }
    _missing = 0;

    final captured = _captured;
    if (captured != null) {
      if (quad.maxDistanceTo(captured) < releaseDistance) return false;
      _captured = null;
    }

    final last = _last;
    _stable = last != null && quad.maxDistanceTo(last) < tolerance ? _stable + 1 : 0;
    _last = quad;
    if (_stable < requiredStableFrames) return false;

    _captured = quad;
    _stable = 0;
    return true;
  }

  void reset() {
    _last = null;
    _captured = null;
    _stable = 0;
    _missing = 0;
  }
}
