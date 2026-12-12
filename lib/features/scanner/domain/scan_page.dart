import 'package:flutter/foundation.dart';
import 'package:ocr_kit/ocr_kit.dart';

// One page of a scan. The source file is never modified: crop, rotation and filter are
// non-destructive edits applied when the page is rendered.
@immutable
class ScanPage {
  const new({
    required this.id,
    required this.sourcePath,
    required this.sourceWidth,
    required this.sourceHeight,
    this.quad = Quad.full,
    this.quarterTurns = 0,
    this.filter = ImageFilter.original,
  });

  factory fromJson(Map<String, dynamic> json) => ScanPage(
    id: json['id'] as String,
    sourcePath: json['source'] as String,
    sourceWidth: json['w'] as int,
    sourceHeight: json['h'] as int,
    quad: Quad.fromJson(json['quad'] as List<dynamic>),
    quarterTurns: json['turns'] as int,
    filter: ImageFilter.values.byName(json['filter'] as String),
  );

  final String id;

  // A JPEG with EXIF orientation already applied.
  final String sourcePath;
  final int sourceWidth;
  final int sourceHeight;
  final Quad quad;
  final int quarterTurns;
  final ImageFilter filter;

  double get sourceAspectRatio => sourceWidth / sourceHeight;

  ScanPage copyWith({Quad? quad, int? quarterTurns, ImageFilter? filter}) => ScanPage(
    id: id,
    sourcePath: sourcePath,
    sourceWidth: sourceWidth,
    sourceHeight: sourceHeight,
    quad: quad ?? this.quad,
    quarterTurns: (quarterTurns ?? this.quarterTurns) % 4,
    filter: filter ?? this.filter,
  );

  ScanPage rotatedClockwise() => copyWith(quarterTurns: quarterTurns + 1);

  Map<String, dynamic> toJson() => {
    'id': id,
    'source': sourcePath,
    'w': sourceWidth,
    'h': sourceHeight,
    'quad': quad.toJson(),
    'turns': quarterTurns,
    'filter': filter.name,
  };

  @override
  bool operator ==(Object other) =>
      other is ScanPage &&
      other.id == id &&
      other.sourcePath == sourcePath &&
      other.sourceWidth == sourceWidth &&
      other.sourceHeight == sourceHeight &&
      other.quad == quad &&
      other.quarterTurns == quarterTurns &&
      other.filter == filter;

  @override
  int get hashCode =>
      Object.hash(id, sourcePath, sourceWidth, sourceHeight, quad, quarterTurns, filter);
}
