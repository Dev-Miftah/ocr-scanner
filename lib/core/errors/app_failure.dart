import 'dart:io';

import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';

// User-facing failures. Each maps to a localised message; screens decide which action to offer.
sealed class AppFailure implements Exception {
  const new();

  factory from(Object error) => switch (error) {
    AppFailure() => error,
    OcrModelMissingException(:final models) => ModelMissingFailure(models),
    OcrCancelledException() => const CancelledFailure(),
    UnsupportedImageException() => const UnsupportedFormatFailure(),
    FileSystemException(:final osError?) when _isDiskFull(osError) => const DiskFullFailure(),
    SocketException() || HttpException() => const NetworkFailure(),
    _ => UnexpectedFailure(error),
  };

  String message(AppLocalizations l10n);

  // ENOSPC on POSIX, ERROR_DISK_FULL / ERROR_HANDLE_DISK_FULL on Windows.
  static bool _isDiskFull(OSError e) => const {28, 39, 112}.contains(e.errorCode);
}

final class ModelMissingFailure extends AppFailure {
  const new(this.models);
  final List<String> models;

  @override
  String message(AppLocalizations l10n) => l10n.errorModelMissing(models.join(', '));
}

final class CancelledFailure extends AppFailure {
  const new();

  @override
  String message(AppLocalizations l10n) => l10n.errorCancelled;
}

final class UnsupportedFormatFailure extends AppFailure {
  const new();

  @override
  String message(AppLocalizations l10n) => l10n.errorUnsupportedFormat;
}

final class DiskFullFailure extends AppFailure {
  const new();

  @override
  String message(AppLocalizations l10n) => l10n.errorDiskFull;
}

final class NetworkFailure extends AppFailure {
  const new();

  @override
  String message(AppLocalizations l10n) => l10n.errorNetwork;
}

final class ChecksumFailure extends AppFailure {
  const new();

  @override
  String message(AppLocalizations l10n) => l10n.errorChecksum;
}

final class CameraPermissionFailure extends AppFailure {
  const new({this.permanentlyDenied = false});
  final bool permanentlyDenied;

  @override
  String message(AppLocalizations l10n) => l10n.errorCameraPermission;
}

final class DocumentNotFoundFailure extends AppFailure {
  const new();

  @override
  String message(AppLocalizations l10n) => l10n.documentNotFound;
}

final class CameraUnavailableFailure extends AppFailure {
  const new();

  @override
  String message(AppLocalizations l10n) => l10n.cameraUnavailable;
}

final class UnexpectedFailure extends AppFailure {
  const new(this.error);
  final Object error;

  @override
  String message(AppLocalizations l10n) => l10n.errorUnexpected('$error');
}
