import 'package:flutter/foundation.dart';
import 'package:ocr_scanner/core/errors/app_failure.dart';

// Errors are caught and shown as friendly messages, so they must be logged here or they vanish.
// Expected failures get one line; anything unexpected goes to FlutterError with its stack trace.
void reportError(Object error, StackTrace stack, {required String context}) {
  final failure = AppFailure.from(error);
  if (failure is! UnexpectedFailure) {
    debugPrint('[$context] ${failure.runtimeType}: $error');
    return;
  }
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: error,
      stack: stack,
      library: 'ocr_scanner',
      context: ErrorDescription(context),
    ),
  );
}
