import 'package:get/get.dart';
import 'package:service_provider/features/auth/business_logic_layer/otp_controller.dart';
import 'package:service_provider/features/auth/business_logic_layer/serviceproviders_controller.dart';
import 'package:service_provider/features/category/business_logic_layer/category_controller.dart';
import 'package:service_provider/features/governmententities/business_logic_layer/governmententities_controller.dart';
import 'package:service_provider/features/home/business_logic_layer/home_controller.dart';
import 'package:service_provider/features/offer/business_logic_layer/offers_controller.dart';
import 'package:service_provider/features/serviceproviders/business_logic_layer/providers_controller.dart';
import 'package:service_provider/features/splash/business_logic_layer/splash_controller.dart';

void resetSessionControllers() {
  _delete<HomeController>();
  _delete<ProviderController>();
  _delete<CategoryController>();
  _delete<OffersController>();
  _delete<GovernmententitiesController>();
  _delete<ServiceprovidersController>();
  _delete<OtpController>();
  _delete<SplashController>();
}

void _delete<T extends GetxController>() {
  if (Get.isRegistered<T>()) {
    Get.delete<T>(force: true);
  }
}
