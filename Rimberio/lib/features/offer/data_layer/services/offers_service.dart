import 'package:dio/dio.dart';
import 'package:service_provider/core/network/api_client.dart';
import 'package:service_provider/features/offer/data_layer/models/offers_model.dart';

class OffersService {
  final Dio _dio = ApiClient.instance;

  Future<List<OfferModel>> getOffers({String? name}) {
    return ApiClient.run(() async {
      final response = await _dio.get(
        '/offers',
        queryParameters: name != null ? {'name': name} : null,
      );
      ApiClient.ensureSuccess(response, 'Failed to load offers');
      return OfferModel.fromJsonList(response.data);
    });
  }
}
