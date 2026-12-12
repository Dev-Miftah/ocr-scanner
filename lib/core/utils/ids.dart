import 'dart:math';

final _random = Random();

// Sortable by creation time, unique enough for local files without a UUID dependency.
String newId() {
  final time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  final noise = _random.nextInt(1 << 32).toRadixString(36).padLeft(7, '0');
  return '$time$noise';
}
