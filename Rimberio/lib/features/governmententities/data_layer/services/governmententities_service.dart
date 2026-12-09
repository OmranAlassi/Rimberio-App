import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../models/government_entity_model.dart';

class GovernmententitiesService {
  final Dio _dio = ApiClient.instance;

  Future<List<GovernmentEntityModel>> getGovernmentEntities({String? name}) {
    return ApiClient.run(() async {
      final response = await _dio.get(
        '/goverment-entities',
        queryParameters: name != null ? {'name': name} : {},
      );
      ApiClient.ensureSuccess(response, 'Entities loading failed');
      return GovernmentEntityModel.fromJsonList(response.data);
    });
  }
}
