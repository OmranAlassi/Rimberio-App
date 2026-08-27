import 'package:flutter/foundation.dart';
import 'package:service_provider/core/error/app_exception.dart';
import 'package:service_provider/core/error/app_feedback.dart';

void installAppErrorHooks() {
  FlutterError.onError = (details) {
    FlutterError.dumpErrorToConsole(details);
    if (AppException.isUserFacing(details.exception)) {
      AppFeedback.error(details.exception);
    }
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    if (AppException.isUserFacing(error)) {
      AppFeedback.error(error);
    }
    return !kDebugMode;
  };
}

void reportZoneError(Object error, StackTrace stack) {
  if (AppException.isUserFacing(error)) {
    AppFeedback.error(error);
  } else if (kDebugMode) {
    FlutterError.dumpErrorToConsole(
      FlutterErrorDetails(exception: error, stack: stack),
    );
  }
}
