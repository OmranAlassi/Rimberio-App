import 'dart:async';

import 'package:get/get.dart' hide Trans;

import '../../../core/error/app_feedback.dart';
import '../../../core/routing/routing_manager.dart';
import '../data_layer/pending_provider_request.dart';
import '../data_layer/saved_login.dart';
import '../data_layer/services/auth_service.dart';
import 'auth_controller.dart';

class OtpController extends GetxController {
  RxInt seconds = 60.obs;
  final AuthService _authService = AuthService();
  RxBool isLoading = false.obs;
  RxBool canResend = false.obs;
  bool isFromRegester = true;
  Timer? timer;

  @override
  void onInit() {
    super.onInit();
    startTimer();
  }

  Future<void> otp(
    String phone,
    String otp,
    int forVerifiyAccount, {
    bool forPasswordReset = false,
  }) async {
    try {
      isLoading.value = true;
      final success = await _authService.otp(
        phone: phone,
        code: otp,
        forVerifiyAccount: forVerifiyAccount,
        persistSession: !forPasswordReset,
      );
      if (success) {
        if (forPasswordReset) {
          Get.offNamedUntil(
            RoutingManager.resetPassword,
            (route) => route.settings.name == RoutingManager.loginScr,
            arguments: {'phone': phone, 'code': otp},
          );
          return;
        }
        if (Get.isRegistered<AuthController>()) {
          Get.find<AuthController>().loadUserData(phone: phone);
        }
        rememberLogin(phone);
        final becameProvider = await PendingProviderRequest.submitAfterSession(
          phone: phone,
        );
        if (!becameProvider) {
          AppFeedback.success('Login successfuly', 'Welcome!');
        }
        Get.offAllNamed(RoutingManager.superHome);
      }
    } catch (e) {
      AppFeedback.error(e, title: 'Login Failed');
    } finally {
      isLoading.value = false;
    }
  }

  void startTimer() {
    canResend.value = false;
    seconds.value = 60;
    timer?.cancel();

    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (seconds.value == 0) {
        timer.cancel();
        canResend.value = true;
      } else {
        seconds.value--;
      }
    });
  }

  String get timeText {
    final s = seconds.value;
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final sec = (s % 60).toString().padLeft(2, '0');
    return '$m:$sec';
  }

  void resendCode(String phoneNumber) {
    if (!canResend.value) return;
    startTimer();
  }

  @override
  void onClose() {
    timer?.cancel();
    super.onClose();
  }
}
