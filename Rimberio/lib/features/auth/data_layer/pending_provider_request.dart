import 'dart:io';

import 'package:get_storage/get_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:service_provider/core/error/app_feedback.dart';
import 'package:service_provider/features/auth/data_layer/services/serviceproviders_services.dart';

const String kPendingProviderKey = 'pending_provider_request';

class PendingProviderRequest {
  static bool get hasPending {
    final raw = GetStorage().read(kPendingProviderKey);
    return raw is Map && raw.isNotEmpty;
  }

  static void clear() {
    final raw = GetStorage().read(kPendingProviderKey);
    GetStorage().remove(kPendingProviderKey);
    if (raw is! Map) {
      return;
    }
    final imagePath = raw['imagePath']?.toString();
    if (imagePath == null || imagePath.isEmpty) {
      return;
    }
    final file = File(imagePath);
    if (file.existsSync()) {
      file.deleteSync();
    }
  }

  static Future<void> save({
    required String phone,
    required String providerName,
    required String discreptionAr,
    required String discreptionEn,
    required String facebookLink,
    required String whatsappLink,
    required String instaLink,
    required int stateId,
    required int categoryid,
    required int subCategoryid,
    required int socialLinkphone,
    required int socialLinkinsta,
    required int socialLinkface,
    required int cityid,
    required String shopNameAr,
    required String shopNameen,
    File? imageFile,
  }) async {
    String? imagePath;
    if (imageFile != null && imageFile.existsSync()) {
      final directory = await getApplicationDocumentsDirectory();
      final destination = File(
        p.join(
          directory.path,
          'pending_provider_${DateTime.now().millisecondsSinceEpoch}.jpg',
        ),
      );
      await imageFile.copy(destination.path);
      imagePath = destination.path;
    }

    GetStorage().write(kPendingProviderKey, {
      'phone': phone,
      'providerName': providerName,
      'discreptionAr': discreptionAr,
      'discreptionEn': discreptionEn,
      'facebookLink': facebookLink,
      'whatsappLink': whatsappLink,
      'instaLink': instaLink,
      'stateId': stateId,
      'categoryid': categoryid,
      'subCategoryid': subCategoryid,
      'socialLinkphone': socialLinkphone,
      'socialLinkinsta': socialLinkinsta,
      'socialLinkface': socialLinkface,
      'cityid': cityid,
      'shopNameAr': shopNameAr,
      'shopNameen': shopNameen,
      'imagePath': imagePath,
    });
  }

  static Future<bool> submitIfAny({String? phone}) async {
    final raw = GetStorage().read(kPendingProviderKey);
    if (raw is! Map) {
      return false;
    }
    final data = Map<String, dynamic>.from(raw);
    final pendingPhone = _digits(data['phone']?.toString());
    final sessionPhone = _digits(phone);
    if (sessionPhone.isNotEmpty &&
        pendingPhone.isNotEmpty &&
        sessionPhone != pendingPhone) {
      return false;
    }
    GetStorage().remove(kPendingProviderKey);

    final imagePath = data['imagePath']?.toString();
    File? imageFile;
    if (imagePath != null &&
        imagePath.isNotEmpty &&
        File(imagePath).existsSync()) {
      imageFile = File(imagePath);
    }

    final success = await ServiceprovidersServices().becomeABrovider(
      phone: data['phone']?.toString() ?? '',
      providerName: data['providerName']?.toString() ?? '',
      shopNameAr: data['shopNameAr']?.toString() ?? '',
      shopNameEn: data['shopNameen']?.toString() ?? '',
      discreptionAr: data['discreptionAr']?.toString() ?? '',
      discreptionEn: data['discreptionEn']?.toString() ?? '',
      facebookLink: data['facebookLink']?.toString() ?? '',
      whatsappLink: data['whatsappLink']?.toString() ?? '',
      instaLink: data['instaLink']?.toString() ?? '',
      stateId: _asInt(data['stateId']),
      cityid: _asInt(data['cityid']),
      categoryid: _asInt(data['categoryid']),
      subCategoryid: _asInt(data['subCategoryid']),
      socialLinkphone: _asInt(data['socialLinkphone'], fallback: 3),
      socialLinkinsta: _asInt(data['socialLinkinsta'], fallback: 2),
      socialLinkface: _asInt(data['socialLinkface'], fallback: 1),
      imageFile: imageFile,
    );

    if (imageFile != null && imageFile.existsSync()) {
      imageFile.deleteSync();
    }
    return success;
  }

  static Future<bool> submitAfterSession({String? phone}) async {
    if (!hasPending) {
      return false;
    }
    try {
      final success = await submitIfAny(phone: phone);
      if (success) {
        AppFeedback.success(
          'Your information accepted',
          'you are now a provider',
        );
      }
      return success;
    } catch (e) {
      AppFeedback.error(e);
      return false;
    }
  }

  static int _asInt(dynamic value, {int fallback = 0}) {
    if (value is int) {
      return value;
    }
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static String _digits(String? value) {
    if (value == null || value.isEmpty) {
      return '';
    }
    var digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('963')) {
      digits = digits.substring(3);
    }
    if (digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    return digits;
  }
}
