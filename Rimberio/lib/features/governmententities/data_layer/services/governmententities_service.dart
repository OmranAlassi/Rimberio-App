import 'package:dio/dio.dart';
import 'package:service_provider/core/network/api_client.dart';
import 'package:service_provider/features/governmententities/data_layer/models/government_entity_model.dart';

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
