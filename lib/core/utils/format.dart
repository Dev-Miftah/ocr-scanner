import 'dart:math' as math;

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  const units = ['KB', 'MB', 'GB'];
  final exponent = math.min((math.log(bytes) / math.log(1024)).floor(), units.length);
  final value = bytes / math.pow(1024, exponent);
  return '${value.toStringAsFixed(value >= 100 ? 0 : 1)} ${units[exponent - 1]}';
}
