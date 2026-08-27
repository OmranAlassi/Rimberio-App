import 'package:dio/dio.dart';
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
  }) {
    return ApiClient.run(() async {
      final formData = FormData.fromMap({
        'provider_name': providerName,
        'shop_name[ar]': shopNameAr,
        'shop_name[en]': shopNameEn,
        'description[ar]': discreptionAr,
        'description[en]': discreptionEn,
        'city_id': cityid.toString(),
        'state_id': stateId.toString(),
        'category_id': categoryid.toString(),
        'sub_category_id': subCategoryid.toString(),
        'social_links': [
          {'type': socialLinkphone, 'value': phone},
          {'type': socialLinkface, 'value': facebookLink},
          {'type': socialLinkinsta, 'value': instaLink},
        ],
      });
      final response = await _dio.post('/service-providers', data: formData);
      ApiClient.ensureSuccess(response, 'Something went wrong');
      return true;
    });
  }
}
