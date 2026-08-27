import 'dart:io';

import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:service_provider/core/network/api_client.dart';

class ServiceprovidersServices {
  final Dio _dio = ApiClient.instance;

  Future<bool> becomeABrovider({
    required String phone,
    required String providerName,
    required String shopNameAr,
    required String shopNameEn,
    required String discreptionAr,
    required String discreptionEn,
    required String facebookLink,
    required String whatsappLink,
    required String instaLink,
    required int stateId,
    required int cityid,
    required int categoryid,
    required int subCategoryid,
    required int socialLinkphone,
    required int socialLinkinsta,
    required int socialLinkface,
    File? imageFile,
  }) {
    return ApiClient.run(() async {
      final hasToken = _hasToken();
      final formData = FormData();

      void field(String key, String value) {
        formData.fields.add(MapEntry(key, value));
      }

      field('provider_name', providerName);
      field('shop_name[ar]', shopNameAr);
      field('shop_name[en]', shopNameEn);
      field('description[ar]', discreptionAr);
      field('description[en]', discreptionEn);
      field('city_id', cityid.toString());
      field('state_id', stateId.toString());
      field('category_id', categoryid.toString());
      field('sub_category_id', subCategoryid.toString());
      field('phone', phone);

      var linkIndex = 0;
      void addLink(int type, String value) {
        final trimmed = value.trim();
        if (trimmed.isEmpty) {
          return;
        }
        field('social_links[$linkIndex][type]', type.toString());
        field('social_links[$linkIndex][value]', trimmed);
        linkIndex++;
      }

      addLink(
        socialLinkphone,
        whatsappLink.trim().isNotEmpty ? whatsappLink : phone,
      );
      addLink(socialLinkface, facebookLink);
      addLink(socialLinkinsta, instaLink);

      if (imageFile != null && imageFile.existsSync()) {
        final fileName =
            'provider_${DateTime.now().millisecondsSinceEpoch}.jpg';
        formData.files.add(
          MapEntry(
            'image',
            await MultipartFile.fromFile(
              imageFile.path,
              filename: fileName,
              contentType: MultipartFile.lookupMediaType(fileName),
            ),
          ),
        );
      }

      final response = await _dio.post(
        '/service-providers',
        data: formData,
        options: Options(extra: {'skipAuth': !hasToken}),
      );
      ApiClient.ensureSuccess(response, 'Something went wrong');
      return true;
    });
  }

  bool _hasToken() {
    final token = GetStorage().read('token');
    return token != null && token.toString().isNotEmpty;
  }
}
