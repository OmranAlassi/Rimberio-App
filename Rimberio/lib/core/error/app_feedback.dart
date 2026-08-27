import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:service_provider/core/error/app_exception.dart';

class AppFeedback {
  static String? _lastMessage;
  static DateTime? _lastShownAt;

  static void error(Object error, {String title = 'Error'}) {
    final message = AppException.from(error).userMessage;
    if (message.trim().isEmpty || !_shouldShow(message)) {
      return;
    }
    _show(
      title: title.tr(),
      message: message,
      background: const Color(0x80CF362E),
    );
  }

  static void success(String title, String message) {
    _show(
      title: title.tr(),
      message: message.tr(),
      background: const Color(0x8044C838),
    );
  }

  static bool _shouldShow(String message) {
    final now = DateTime.now();
    if (_lastMessage == message &&
        _lastShownAt != null &&
        now.difference(_lastShownAt!) < const Duration(seconds: 3)) {
      return false;
    }
    _lastMessage = message;
    _lastShownAt = now;
    return true;
  }

  static void _show({
    required String title,
    required String message,
    required Color background,
  }) {
    if (Get.context == null) {
      return;
    }
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: background,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 4),
    );
  }
}
