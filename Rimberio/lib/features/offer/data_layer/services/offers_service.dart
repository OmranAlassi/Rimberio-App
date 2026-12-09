import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../models/offers_model.dart';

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
