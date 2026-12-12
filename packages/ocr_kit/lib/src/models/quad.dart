import 'dart:math' as math;

import 'package:meta/meta.dart';

// A point in image space normalised to 0..1, so it survives resizing.
@immutable
final class NormalizedPoint {
  const new(this.x, this.y);

  factory fromJson(List<dynamic> json) =>
      NormalizedPoint((json[0] as num).toDouble(), (json[1] as num).toDouble());

  final double x;
  final double y;

  NormalizedPoint clamp() => NormalizedPoint(x.clamp(0, 1), y.clamp(0, 1));

  double distanceTo(NormalizedPoint other) =>
      math.sqrt(math.pow(x - other.x, 2) + math.pow(y - other.y, 2));

  List<double> toJson() => [x, y];

  @override
  bool operator ==(Object other) => other is NormalizedPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);
}

// Document corners in order: top-left, top-right, bottom-right, bottom-left.
@immutable
final class Quad {
  const new(this.topLeft, this.topRight, this.bottomRight, this.bottomLeft);

  factory fromPoints(List<NormalizedPoint> points) {
    assert(points.length == 4, 'A quad needs exactly 4 points');
    // Classic ordering: smallest x+y is TL, largest is BR; smallest y-x is TR, largest is BL.
    final bySum = [...points]..sort((a, b) => (a.x + a.y).compareTo(b.x + b.y));
    final byDiff = [...points]..sort((a, b) => (a.y - a.x).compareTo(b.y - b.x));
    return Quad(bySum.first, byDiff.first, bySum.last, byDiff.last);
  }

  factory fromJson(List<dynamic> json) => Quad(
    NormalizedPoint.fromJson(json[0] as List<dynamic>),
    NormalizedPoint.fromJson(json[1] as List<dynamic>),
    NormalizedPoint.fromJson(json[2] as List<dynamic>),
    NormalizedPoint.fromJson(json[3] as List<dynamic>),
  );

  static const full = Quad(
    NormalizedPoint(0, 0),
    NormalizedPoint(1, 0),
    NormalizedPoint(1, 1),
    NormalizedPoint(0, 1),
  );

  final NormalizedPoint topLeft;
  final NormalizedPoint topRight;
  final NormalizedPoint bottomRight;
  final NormalizedPoint bottomLeft;

  List<NormalizedPoint> get points => [topLeft, topRight, bottomRight, bottomLeft];

  bool get isFull => this == full;

  Quad copyWithPoint(int index, NormalizedPoint point) {
    final p = points..[index] = point.clamp();
    return Quad(p[0], p[1], p[2], p[3]);
  }

  // Largest corner displacement; used to judge whether the camera view is steady.
  double maxDistanceTo(Quad other) {
    var max = 0.0;
    for (var i = 0; i < 4; i++) {
      max = math.max(max, points[i].distanceTo(other.points[i]));
    }
    return max;
  }

  // Where the corners land after the image itself is rotated clockwise.
  Quad rotated(int quarterTurnsClockwise) {
    final turns = quarterTurnsClockwise % 4;
    if (turns == 0) return this;
    NormalizedPoint turn(NormalizedPoint p) => switch (turns) {
      1 => NormalizedPoint(1 - p.y, p.x),
      2 => NormalizedPoint(1 - p.x, 1 - p.y),
      _ => NormalizedPoint(p.y, 1 - p.x),
    };
    return Quad.fromPoints([for (final p in points) turn(p)]);
  }

  Quad lerp(Quad other, double t) => Quad(
    _lerp(topLeft, other.topLeft, t),
    _lerp(topRight, other.topRight, t),
    _lerp(bottomRight, other.bottomRight, t),
    _lerp(bottomLeft, other.bottomLeft, t),
  );

  List<List<double>> toJson() => [for (final p in points) p.toJson()];

  static NormalizedPoint _lerp(NormalizedPoint a, NormalizedPoint b, double t) =>
      NormalizedPoint(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t);

  @override
  bool operator ==(Object other) =>
      other is Quad &&
      other.topLeft == topLeft &&
      other.topRight == topRight &&
      other.bottomRight == bottomRight &&
      other.bottomLeft == bottomLeft;

  @override
  int get hashCode => Object.hash(topLeft, topRight, bottomRight, bottomLeft);
}
