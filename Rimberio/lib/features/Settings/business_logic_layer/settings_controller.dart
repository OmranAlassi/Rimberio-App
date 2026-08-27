import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:image_picker/image_picker.dart';
import 'package:service_provider/core/error/app_exception.dart';
import 'package:service_provider/core/error/app_feedback.dart';
import 'package:service_provider/common/widgets/app_user_avatar.dart';
import 'package:service_provider/features/category/business_logic_layer/category_controller.dart';
import 'package:service_provider/features/governmententities/business_logic_layer/governmententities_controller.dart';
import 'package:service_provider/features/home/business_logic_layer/home_controller.dart';
import 'package:service_provider/features/offer/business_logic_layer/offers_controller.dart';
import 'package:service_provider/features/serviceproviders/business_logic_layer/providers_controller.dart';
import 'package:service_provider/features/Settings/data_layer/services/settings_service.dart';
import 'package:service_provider/features/auth/business_logic_layer/auth_controller.dart';

class SettingsController extends GetxController {
  Rx<File?> imageFile = Rx<File?>(null);

  final SettingsService settingsService = SettingsService();
  RxBool isLoading = false.obs;
  RxBool isAboutUsExpanded = false.obs;
  RxList<Map<String, String>> privacyItems = <Map<String, String>>[].obs;
  RxString aboutUsContent = "".obs;
  RxString facebookUrl = "".obs;
  RxString instagramUrl = "".obs;
  RxString whatsappNumber = "".obs;
  RxString phoneNumber = "".obs;

  @override
  void onInit() {
    super.onInit();
    loadContentPages();
  }

  Future<void> changeLanguage(BuildContext context, Locale locale) async {
    if (Get.isBottomSheetOpen ?? false) {
      Get.back();
    }

    try {
      // Awaited, the new translation file has to be loaded before rebuilding
      await context.setLocale(locale);
      await Get.updateLocale(locale);

      // Server text is requested with the Accept-Language header, so the data
      // already in memory still holds the previous language
      if (Get.isRegistered<AuthController>()) {
        await Get.find<AuthController>().refreshLocalizedProfile();
      }
      loadContentPages();

      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().loadTags();
      }
      if (Get.isRegistered<CategoryController>()) {
        Get.find<CategoryController>().loadCategories();
      }
      if (Get.isRegistered<GovernmententitiesController>()) {
        Get.find<GovernmententitiesController>().fetchGovEntities();
      }
      if (Get.isRegistered<OffersController>()) {
        Get.find<OffersController>().loadOffers();
      }
      if (Get.isRegistered<ProviderController>()) {
        Get.find<ProviderController>().getProviders();
      }

      Get.forceAppUpdate();
    } catch (e) {
      AppFeedback.error(e);
    }
  }

  void toggleAboutUsExpanded() {
    isAboutUsExpanded.value = !isAboutUsExpanded.value;
  }

  Future<void> pickImage() async {
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        imageQuality: 70,
      );

      if (pickedFile != null) {
        imageFile.value = await persistUserAvatar(File(pickedFile.path));
      }
    } catch (e) {
      AppFeedback.error(AppException.local('Unable to pick image'));
    }
  }

  Future<void> sendContactMessage({
    required String firstName,
    required String lastName,
    required String phone,
    required String message,
  }) async {
    try {
      isLoading.value = true;
      bool success = await settingsService.contactUs(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        message: message,
      );

      if (success) {
        Get.back();
        AppFeedback.success(
          'Success',
          'Your message has been sent successfully',
        );
      }
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadContentPages() async {
    isLoading.value = true;
    try {
      final pages = await settingsService.getPages();
      final privacyPage = pages.where(
        (p) => p.title.toLowerCase().contains('privacy'),
      );
      privacyItems.value = privacyPage.isEmpty
          ? []
          : parsePrivacyContent(privacyPage.first.content);

      final aboutPages = pages.where(
        (p) => p.title.toLowerCase().contains('about'),
      );
      if (aboutPages.isEmpty) {
        return;
      }
      final page = aboutPages.first;
      final rawContent = page.content;
      facebookUrl.value = extractUrl(
        rawContent,
        r'https://www.facebook.com/[^\s<]+',
      );
      instagramUrl.value = extractUrl(
        rawContent,
        r'https://www.instagram.com/[^\s<]+',
      );
      final rawNumber = extractUrl(rawContent, r'\+963[\s0-9]+');
      final cleanNumber = cleanPhoneNumber(rawNumber);
      whatsappNumber.value = 'https://wa.me/$cleanNumber';
      phoneNumber.value = cleanNumber;
      aboutUsContent.value = rawContent
          .replaceAll(RegExp(r'https?://[^\s<]+'), '')
          .replaceAll(RegExp(r'\+963[\s0-9]+'), '')
          .replaceAll('&nbsp;', ' ')
          .replaceAll(RegExp(r'<[^>]*>'), '')
          .trim();
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadPrivacyPage() => loadContentPages();

  Future<void> loadAboutUsPage() => loadContentPages();

  String cleanPhoneNumber(String phone) {
    return phone.replaceAll(RegExp(r'\s+'), '');
  }

  String extractUrl(String text, String pattern) {
    final regExp = RegExp(pattern);
    final match = regExp.firstMatch(text);
    return match != null ? match.group(0)! : "";
  }

  List<Map<String, String>> parsePrivacyContent(String html) {
    // The tags carry attributes in Arabic, like <h3 dir="rtl">
    final RegExp regExp = RegExp(
      r'<h3[^>]*>(.*?)<\/h3>\s*<p[^>]*>(.*?)<\/p>',
      dotAll: true,
    );

    final matches = regExp.allMatches(html);

    return matches.map((m) {
      return {
        'title': cleanHtml(m.group(1)!),
        'description': cleanHtml(m.group(2)!),
      };
    }).toList();
  }

  String cleanHtml(String value) {
    return value
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
