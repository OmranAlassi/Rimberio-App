import 'dart:io';

import 'package:get/get.dart' hide Trans;
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:service_provider/core/error/app_exception.dart';
import 'package:service_provider/core/error/app_feedback.dart';
import 'package:service_provider/core/routing/routing_manager.dart';
import 'package:service_provider/features/auth/data_layer/pending_provider_request.dart';
import 'package:service_provider/features/auth/data_layer/services/auth_service.dart';
import 'package:service_provider/features/auth/data_layer/services/serviceproviders_services.dart';

class ServiceprovidersController extends GetxController {
  final ServiceprovidersServices _serviceprovidersServices =
      ServiceprovidersServices();
  final AuthService _authService = AuthService();
  RxBool isLoading = false.obs;
  Rx<File?> imageFile = Rx<File?>(null);

  bool get _hasToken {
    final token = GetStorage().read('token');
    return token != null && token.toString().isNotEmpty;
  }

  Future<void> pickImage() async {
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        imageQuality: 70,
      );
      if (pickedFile != null) {
        imageFile.value = File(pickedFile.path);
      }
    } catch (e) {
      AppFeedback.error(AppException.local('Unable to pick image'));
    }
  }

  Future<bool> providerRequest(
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

      if (!_hasToken) {
        await PendingProviderRequest.save(
          phone: phone,
          providerName: providerName,
          discreptionAr: discreptionAr,
          discreptionEn: discreptionEn,
          facebookLink: facebookLink,
          whatsappLink: whatsappLink,
          instaLink: instaLink,
          stateId: stateId,
          categoryid: categoryid,
          subCategoryid: subCategoryid,
          socialLinkphone: socialLinkphone,
          socialLinkinsta: socialLinkinsta,
          socialLinkface: socialLinkface,
          cityid: cityid,
          shopNameAr: shopNameAr,
          shopNameen: shopNameen,
          imageFile: imageFile.value,
        );
        final names = _splitName(providerName, shopNameAr);
        final password = 'Aa1${DateTime.now().millisecondsSinceEpoch}';
        await _authService.signup(
          phone: phone,
          firstname: names.$1,
          lastname: names.$2,
          stateId: stateId,
          cityid: cityid,
          password: password,
          passwordconfirmation: password,
        );
        imageFile.value = null;
        AppFeedback.success(
          'Your information accepted',
          'you will resive a code message',
        );
        Get.offNamed(RoutingManager.verifyScr, arguments: phone);
        return false;
      }

      final success = await _serviceprovidersServices.becomeABrovider(
        phone: phone,
        socialLinkphone: socialLinkphone,
        providerName: providerName,
        shopNameAr: shopNameAr,
        shopNameEn: shopNameen,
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
        imageFile: imageFile.value,
      );

      if (success) {
        imageFile.value = null;
        PendingProviderRequest.clear();
        AppFeedback.success(
          'Your information accepted',
          'you are now a provider',
        );
        return true;
      }
      return false;
    } catch (e) {
      AppFeedback.error(e);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  (String, String) _splitName(String providerName, String shopName) {
    final parts = providerName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    final firstName = parts.isEmpty ? 'Provider' : parts.first;
    if (parts.length > 1) {
      return (firstName, parts.sublist(1).join(' '));
    }
    final lastName = shopName.trim().isEmpty ? 'Provider' : shopName.trim();
    return (firstName, lastName);
  }
}
