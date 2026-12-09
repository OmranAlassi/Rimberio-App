import 'dart:async';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../core/routing/routing_manager.dart';

class SplashController extends GetxController {
  final box = GetStorage();
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    _timer = Timer(const Duration(seconds: 1), () {
      if (isClosed) {
        return;
      }
      final token = box.read('token');
      if (token == null || token.toString().isEmpty) {
        Get.offAllNamed(RoutingManager.loginScr);
      } else {
        Get.offAllNamed(RoutingManager.superHome);
      }
    });
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
