import 'package:flutter_test/flutter_test.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/features/scanner/domain/auto_capture_tracker.dart';

Quad _quad(double offset) => Quad(
  NormalizedPoint(0.1 + offset, 0.1),
  NormalizedPoint(0.9 + offset, 0.1),
  NormalizedPoint(0.9 + offset, 0.9),
  NormalizedPoint(0.1 + offset, 0.9),
);

void main() {
  test('fires once the outline has been steady for the required frames', () {
    final tracker = AutoCaptureTracker(requiredStableFrames: 3);
    final results = [for (var i = 0; i < 4; i++) tracker.update(_quad(i * 0.001))];
    expect(results, [false, false, false, true]);
    expect(tracker.isArmed, isFalse);
  });

  test('movement resets the countdown', () {
    final tracker = AutoCaptureTracker(requiredStableFrames: 2)
      ..update(_quad(0))
      ..update(_quad(0));
    expect(tracker.progress, 0.5);
    expect(tracker.update(_quad(0.05)), isFalse);
    expect(tracker.progress, 0);
  });

  test('waits for a new page before firing again', () {
    final tracker = AutoCaptureTracker(requiredStableFrames: 1)..update(_quad(0));
    expect(tracker.update(_quad(0)), isTrue);
    expect(tracker.update(_quad(0)), isFalse);
    expect(tracker.update(_quad(0)), isFalse);

    // The page is swapped: the outline disappears for a few frames.
    for (var i = 0; i < 3; i++) {
      tracker.update(null);
    }
    expect(tracker.isArmed, isTrue);
    tracker.update(_quad(0));
    expect(tracker.update(_quad(0)), isTrue);
  });

  test('a clearly different outline re-arms without disappearing', () {
    final tracker = AutoCaptureTracker(requiredStableFrames: 1)..update(_quad(0));
    expect(tracker.update(_quad(0)), isTrue);
    tracker.update(_quad(0.3));
    expect(tracker.isArmed, isTrue);
    expect(tracker.update(_quad(0.3)), isTrue);
  });
}
