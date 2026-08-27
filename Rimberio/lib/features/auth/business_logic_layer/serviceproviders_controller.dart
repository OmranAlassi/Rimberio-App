import 'package:get/get.dart' hide Trans;
import 'package:service_provider/core/error/app_feedback.dart';
import 'package:service_provider/features/auth/data_layer/services/serviceproviders_services.dart';

class ServiceprovidersController extends GetxController {
  final ServiceprovidersServices _serviceprovidersServices =
      ServiceprovidersServices();
  RxBool isLoading = false.obs;

  Future<void> providerRequest(
    String phone,
    String providerName,
    String discreptionAr,
    String discreptionEn,
    String facebookLink,
    String whatsappLink,
    String instaLink,
    int stateId,
    int categoryid,
    int subCategoryid,
    int socialLinkphone,
    int socialLinkinsta,
    int socialLinkface,
    int cityid,
    String shopNameAr,
    String shopNameen,
  ) async {
    try {
      isLoading.value = true;
      final success = await _serviceprovidersServices.becomeABrovider(
        phone: phone,
        socialLinkphone: socialLinkphone,
        providerName: providerName,
        shopNameAr: shopNameAr,
        shopNameEn: shopNameAr,
        discreptionAr: discreptionAr,
        discreptionEn: discreptionEn,
        facebookLink: facebookLink,
        socialLinkface: socialLinkface,
        whatsappLink: whatsappLink,
        instaLink: instaLink,
        socialLinkinsta: socialLinkinsta,
        stateId: stateId,
        cityid: cityid,
        categoryid: categoryid,
        subCategoryid: subCategoryid,
      );

      if (success) {
        AppFeedback.success(
          'Your information accepted',
          'you are now a provider',
        );
      }
    } catch (e) {
      AppFeedback.error(e, title: 'Signup Failed');
    } finally {
      isLoading.value = false;
    }
  }
}
